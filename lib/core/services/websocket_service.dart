import 'dart:async';
import 'dart:convert';
import 'package:get/get.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:web_socket_channel/status.dart' as status;
import '../../core/constants/app_constants.dart';
import '../../models/chat_message.dart';
import '../../models/user.dart';

/// WebSocket Service for real-time chat communication
class WebSocketService extends GetxService {
  static WebSocketService get instance => Get.find<WebSocketService>();

  WebSocketChannel? _channel;
  Timer? _heartbeatTimer;
  Timer? _reconnectTimer;
  int _reconnectAttempts = 0;
  final int _maxReconnectAttempts = 5;

  // Reactive state
  final connectionState = AppConstants.disconnected.obs;
  final messages = <ChatMessage>[].obs;
  final users = <User>[].obs;
  final currentUser = Rx<User?>(null);

  // Streams for UI binding
  StreamController<ChatMessage>? _messageController;
  StreamController<User>? _userController;
  StreamController<String>? _connectionController;

  Stream<ChatMessage> get messageStream =>
      _messageController?.stream ?? const Stream.empty();
  Stream<User> get userStream =>
      _userController?.stream ?? const Stream.empty();
  Stream<String> get connectionStream =>
      _connectionController?.stream ?? const Stream.empty();

  @override
  void onInit() {
    super.onInit();
    _initializeStreams();
  }

  @override
  void onClose() {
    disconnect();
    _cleanup();
    super.onClose();
  }

  /// Initialize stream controllers
  void _initializeStreams() {
    _messageController = StreamController<ChatMessage>.broadcast();
    _userController = StreamController<User>.broadcast();
    _connectionController = StreamController<String>.broadcast();
  }

  /// Connect to WebSocket server
  Future<bool> connect(String username) async {
    print('--- Attempting to connect with username: $username ---');
    if (_channel != null) {
      print('--- Channel already exists, disconnecting first. ---');
      await disconnect();
    }

    try {
      connectionState.value = AppConstants.connecting;
      _connectionController?.add(connectionState.value);

      final wsUrl = Uri.parse(AppConstants.websocketUrl);
      print('--- Connecting to WebSocket URL: $wsUrl ---');

      // Create WebSocket connection
      _channel = WebSocketChannel.connect(wsUrl);

      print('--- WebSocket channel created. Waiting for connection... ---');

      // Handle connection established
      _channel!.sink.done
          .then((_) {
            _handleConnectionClosed();
          })
          .catchError((error) {
            _handleConnectionError(error);
          });

      // Listen for incoming messages
      _channel!.stream.listen(
        _handleIncomingMessage,
        onError: _handleConnectionError,
        onDone: _handleConnectionClosed,
      );

      // Send join message
      final joinMessage = {
        'type': 'join',
        'username': username,
        'timestamp': DateTime.now().toIso8601String(),
      };

      _channel!.sink.add(jsonEncode(joinMessage));

      // Start heartbeat
      _startHeartbeat();

      connectionState.value = AppConstants.connected;
      _connectionController?.add(connectionState.value);

      return true;
    } catch (e) {
      connectionState.value = AppConstants.error;
      _connectionController?.add(connectionState.value);
      return false;
    }
  }

  /// Disconnect from WebSocket server
  Future<void> disconnect() async {
    try {
      // Stop timers
      _stopHeartbeat();
      _stopReconnectTimer();

      // Send disconnect message
      if (_channel != null) {
        final disconnectMessage = {
          'type': 'leave',
          'timestamp': DateTime.now().toIso8601String(),
        };
        _channel!.sink.add(jsonEncode(disconnectMessage));
        await _channel!.sink.close(status.normalClosure);
      }

      _channel = null;
      connectionState.value = AppConstants.disconnected;
      _connectionController?.add(connectionState.value);
    } catch (e) {
      // Handle disconnect error silently
    }
  }

  /// Send a chat message
  void sendMessage(String content, {String? replyToMessageId}) {
    if (_channel == null || connectionState.value != AppConstants.connected) {
      return;
    }

    try {
      final message = ChatMessage.createText(
        content: content,
        senderId: currentUser.value?.id ?? '',
        senderName: currentUser.value?.username,
        replyToMessageId: replyToMessageId,
      );

      // Add to local messages immediately for UI responsiveness
      messages.add(message);

      final messageData = {
        'type': 'message',
        'id': message.id,
        'content': message.content,
        'senderId': message.senderId,
        'senderName': message.senderName,
        'timestamp': message.timestamp.toIso8601String(),
        'replyToMessageId': replyToMessageId,
      };

      _channel!.sink.add(jsonEncode(messageData));
    } catch (e) {
      // Handle send error
      print('Error sending message: $e');
    }
  }

  /// Handle incoming WebSocket messages
  void _handleIncomingMessage(dynamic data) {
    try {
      final messageData = jsonDecode(data as String);
      final type = messageData['type'];

      switch (type) {
        case 'message':
          _handleChatMessage(messageData);
          break;
        case 'user_joined':
          _handleUserJoined(messageData);
          break;
        case 'user_left':
          _handleUserLeft(messageData);
          break;
        case 'user_list':
          _handleUserList(messageData);
          break;
        case 'pong':
          // Handle heartbeat response
          break;
        default:
          print('Unknown message type: $type');
      }
    } catch (e) {
      print('Error parsing incoming message: $e');
    }
  }

  /// Handle chat message received
  void _handleChatMessage(Map<String, dynamic> data) {
    final message = ChatMessage.fromJson(data);

    // Check if the message already exists to avoid duplicates.
    final existingIndex = messages.indexWhere((m) => m.id == message.id);

    if (existingIndex >= 0) {
      // If it's our own message being confirmed by the server, update its status.
      if (message.senderId == currentUser.value?.id) {
        messages[existingIndex] = message.copyWith(status: AppConstants.sent);
      }
    } else {
      // If it's a new message from anyone, add it to the list.
      messages.add(message);
    }
    // Always notify listeners about changes.
    _messageController?.add(message);
  }

  /// Handle user joined event
  void _handleUserJoined(Map<String, dynamic> data) {
    final user = User.fromJson(data['user']);
    users.addIf((u) => u.id != user.id, user);
    _userController?.add(user);
  }

  /// Handle user left event
  void _handleUserLeft(Map<String, dynamic> data) {
    final userId = data['userId'] as String;
    users.removeWhere((user) => user.id == userId);
  }

  /// Handle user list update
  void _handleUserList(Map<String, dynamic> data) {
    final userList = data['users'] as List;
    users.clear();
    users.addAll(userList.map((userData) => User.fromJson(userData)).toList());
  }

  /// Handle connection closed
  void _handleConnectionClosed() {
    print('--- WebSocket connection closed. ---');
    if (connectionState.value == AppConstants.connected) {
      connectionState.value = AppConstants.disconnected;
      _connectionController?.add(connectionState.value);
      _attemptReconnect();
    }
  }

  /// Handle connection error
  void _handleConnectionError(dynamic error) {
    print('--- WebSocket connection error: $error ---');
    connectionState.value = AppConstants.error;
    _connectionController?.add(connectionState.value);
    _attemptReconnect();
  }

  /// Attempt to reconnect
  void _attemptReconnect() {
    if (_reconnectAttempts < _maxReconnectAttempts) {
      _reconnectAttempts++;
      connectionState.value = AppConstants.reconnecting;
      _connectionController?.add(connectionState.value);

      _reconnectTimer = Timer(Duration(seconds: _reconnectAttempts * 2), () {
        // Reconnect logic would go here
        // For now, we'll rely on the UI to handle reconnection
      });
    }
  }

  /// Start heartbeat to keep connection alive
  void _startHeartbeat() {
    _heartbeatTimer = Timer.periodic(AppConstants.heartbeatInterval, (timer) {
      if (_channel != null && connectionState.value == AppConstants.connected) {
        _channel!.sink.add(jsonEncode({'type': 'ping'}));
      }
    });
  }

  /// Stop heartbeat
  void _stopHeartbeat() {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = null;
  }

  /// Stop reconnection attempts
  void _stopReconnectTimer() {
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    _reconnectAttempts = 0;
  }

  /// Cleanup resources
  void _cleanup() {
    _messageController?.close();
    _userController?.close();
    _connectionController?.close();
  }

  /// Check if connected
  bool get isConnected => connectionState.value == AppConstants.connected;

  /// Get connection status for UI
  String get connectionStatus {
    switch (connectionState.value) {
      case AppConstants.connected:
        return 'Connected';
      case AppConstants.connecting:
        return 'Connecting...';
      case AppConstants.disconnected:
        return 'Disconnected';
      case AppConstants.reconnecting:
        return 'Reconnecting...';
      case AppConstants.error:
        return 'Connection Error';
      default:
        return 'Unknown';
    }
  }

  /// Set current user
  void setCurrentUser(User user) {
    currentUser.value = user;
  }

  /// Clear all messages
  void clearMessages() {
    messages.clear();
  }

  /// Clear all users except current
  void clearUsers() {
    final currentUserId = currentUser.value?.id;
    users.removeWhere((user) => user.id == currentUserId);
  }
}
