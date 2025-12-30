import 'package:get/get.dart';
import '../models/chat_message.dart';
import '../models/user.dart';
import '../core/services/websocket_service.dart';
import '../core/constants/app_constants.dart';
import 'auth_controller.dart';

/// Chat Controller for managing chat functionality
class ChatController extends GetxController {
  static ChatController get instance => Get.find<ChatController>();

  final websocketService = WebSocketService.instance;

  // Reactive state
  RxList<ChatMessage> get messages => websocketService.messages;
  final users = <User>[].obs;
  final connectionState = AppConstants.disconnected.obs;
  final currentMessage = ''.obs;
  // isConnected is redundant. We will derive the connection status directly
  // from the connectionState for better reliability.

  @override
  void onInit() {
    super.onInit();
    _initializeStreams();
  }

  @override
  void onReady() {
    super.onReady();
    _loadInitialData();
  }

  /// Initialize streams for reactive updates
  void _initializeStreams() {
    // Listen to WebSocket service streams
    websocketService.messageStream.listen(_handleNewMessage);
    websocketService.userStream.listen(_handleUserUpdate);
    websocketService.connectionStream.listen(_handleConnectionUpdate);

    // Bind to reactive properties
    ever(messages, _updateMessageCount);
    ever(connectionState, _handleConnectionStateChange);
  }

  /// Load initial data from WebSocket service
  void _loadInitialData() {
    // The messages list is now a direct reference, so no binding is needed.
    // We still bind the other streams for users and connection state.
    users.bindStream(websocketService.users.stream);
    connectionState.bindStream(websocketService.connectionState.stream);
  }

  /// Handle new incoming messages
  void _handleNewMessage(ChatMessage message) {
    // This will be called when new messages arrive via WebSocket
    print('New message received: ${message.content}');
  }

  /// Handle user updates
  void _handleUserUpdate(User user) {
    print(
      'User update: ${user.username} - ${user.isOnline ? "online" : "offline"}',
    );
  }

  /// Handle connection state updates
  void _handleConnectionStateChange(String state) {
    print('Connection state changed: $state');
  }

  /// Handle connection updates
  void _handleConnectionUpdate(String state) {
    _handleConnectionStateChange(state);
  }

  /// Update message count (for UI updates)
  void _updateMessageCount(List<ChatMessage> messageList) {
    // This can be used to trigger UI updates or notifications
  }

  /// Connect to chat server
  Future<bool> connectToServer(String username) async {
    final success = await websocketService.connect(username);
    if (success) {
      // Clear any existing messages
      messages.clear();
    }
    return success;
  }

  /// Disconnect from chat server
  Future<void> disconnectFromServer() async {
    await websocketService.disconnect();
  }

  /// Send a message
  void sendMessage() {
    final messageText = currentMessage.value.trim();
    if (messageText.isEmpty ||
        connectionState.value != AppConstants.connected) {
      return;
    }

    if (messageText.length > AppConstants.maxMessageLength) {
      return;
    }

    try {
      // Send message via WebSocket
      websocketService.sendMessage(messageText);

      // Clear input
      currentMessage.value = '';
    } catch (e) {
      print('Error sending message: $e');
    }
  }

  /// Handle message input change
  void onMessageChanged(String message) {
    currentMessage.value = message;
  }

  /// Check if message can be sent
  bool get canSendMessage {
    return connectionState.value == AppConstants.connected &&
        currentMessage.value.trim().isNotEmpty &&
        currentMessage.value.length <= AppConstants.maxMessageLength;
  }

  /// Get filtered messages (excluding system messages)
  List<ChatMessage> get visibleMessages {
    return messages
        .where((message) => message.type == AppConstants.textMessage)
        .toList();
  }

  /// Get online users
  List<User> get onlineUsers {
    return users.where((user) => user.isOnline).toList();
  }

  /// Get offline users
  List<User> get offlineUsers {
    return users.where((user) => !user.isOnline).toList();
  }

  /// Get total user count
  int get totalUsers => users.length;

  /// Get online user count
  int get onlineUserCount => onlineUsers.length;

  /// Get message count
  int get messageCount => messages.length;

  /// Get connection status text
  String get connectionStatusText {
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

  /// Get connection status color
  String get connectionStatusColor {
    switch (connectionState.value) {
      case AppConstants.connected:
        return 'green';
      case AppConstants.connecting:
      case AppConstants.reconnecting:
        return 'orange';
      case AppConstants.disconnected:
        return 'gray';
      case AppConstants.error:
        return 'red';
      default:
        return 'gray';
    }
  }

  /// Clear all messages
  void clearMessages() {
    websocketService.clearMessages();
  }

  /// Clear all users
  void clearUsers() {
    websocketService.clearUsers();
  }

  /// Retry connection
  Future<bool> retryConnection() async {
    final username = AuthController.instance.currentUsername;
    if (username == null) {
      return false;
    }

    return await connectToServer(username);
  }

  /// Get message timestamp for display
  String formatMessageTime(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inDays > 0) {
      return '${timestamp.day}/${timestamp.month} ${timestamp.hour}:${timestamp.minute.toString().padLeft(2, '0')}';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'now';
    }
  }

  /// Check if user can see typing indicators
  bool get canShowTyping => connectionState.value == AppConstants.connected;

  /// Get welcome message
  String getWelcomeMessage() {
    final username = AuthController.instance.currentUsername;
    if (username != null) {
      return 'Welcome to the chat, $username!';
    }
    return 'Welcome to the chat!';
  }

  @override
  void onClose() {
    // Cleanup if needed
    super.onClose();
  }
}
