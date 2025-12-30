import '../core/constants/app_constants.dart';

/// Chat message model
class ChatMessage {
  final String id;
  final String content;
  final String type;
  final String senderId;
  final String? senderName;
  final DateTime timestamp;
  final String status;
  final String? replyToMessageId;
  final Map<
    String,
    dynamic
  >?
  metadata;

  ChatMessage({
    required this.id,
    required this.content,
    required this.type,
    required this.senderId,
    this.senderName,
    required this.timestamp,
    this.status = AppConstants.pending,
    this.replyToMessageId,
    this.metadata,
  });

  /// Create a new text message
  factory ChatMessage.createText({
    required String content,
    required String senderId,
    String? senderName,
    String? replyToMessageId,
  }) {
    return ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      content: content,
      type: AppConstants.textMessage,
      senderId: senderId,
      senderName: senderName,
      timestamp: DateTime.now(),
      status: AppConstants.pending,
      replyToMessageId: replyToMessageId,
    );
  }

  /// Create message from JSON (WebSocket data)
  factory ChatMessage.fromJson(
    Map<
      String,
      dynamic
    >
    json,
  ) {
    return ChatMessage(
      id:
          json['id'] ??
          '',
      content:
          json['content'] ??
          '',
      type:
          json['type'] ??
          AppConstants.textMessage,
      senderId:
          json['senderId'] ??
          '',
      senderName: json['senderName'],
      timestamp:
          json['timestamp'] !=
              null
          ? DateTime.parse(
              json['timestamp'],
            )
          : DateTime.now(),
      status:
          json['status'] ??
          AppConstants.pending,
      replyToMessageId: json['replyToMessageId'],
      metadata: json['metadata'],
    );
  }

  /// Convert message to JSON
  Map<
    String,
    dynamic
  >
  toJson() {
    return {
      'id': id,
      'content': content,
      'type': type,
      'senderId': senderId,
      'senderName': senderName,
      'timestamp': timestamp.toIso8601String(),
      'status': status,
      'replyToMessageId': replyToMessageId,
      'metadata': metadata,
    };
  }

  /// Create a copy of the message with updated fields
  ChatMessage copyWith({
    String? id,
    String? content,
    String? type,
    String? senderId,
    String? senderName,
    DateTime? timestamp,
    String? status,
    String? replyToMessageId,
    Map<
      String,
      dynamic
    >?
    metadata,
  }) {
    return ChatMessage(
      id:
          id ??
          this.id,
      content:
          content ??
          this.content,
      type:
          type ??
          this.type,
      senderId:
          senderId ??
          this.senderId,
      senderName:
          senderName ??
          this.senderName,
      timestamp:
          timestamp ??
          this.timestamp,
      status:
          status ??
          this.status,
      replyToMessageId:
          replyToMessageId ??
          this.replyToMessageId,
      metadata:
          metadata ??
          this.metadata,
    );
  }

  /// Check if message is sent by current user
  bool get isMine => senderId.isNotEmpty; // Will be updated with actual user ID

  /// Check if message is pending
  bool get isPending =>
      status ==
      AppConstants.pending;

  /// Check if message is sent
  bool get isSent =>
      status ==
      AppConstants.sent;

  /// Check if message is delivered
  bool get isDelivered =>
      status ==
      AppConstants.delivered;

  /// Check if message is read
  bool get isRead =>
      status ==
      AppConstants.read;

  /// Format timestamp for display
  String get formattedTime {
    final now = DateTime.now();
    final difference = now.difference(
      timestamp,
    );

    if (difference.inDays >
        0) {
      return '${timestamp.day}/${timestamp.month} ${timestamp.hour}:${timestamp.minute.toString().padLeft(2, '0')}';
    } else if (difference.inHours >
        0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes >
        0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'now';
    }
  }

  @override
  bool
  operator ==(
    Object other,
  ) =>
      identical(
        this,
        other,
      ) ||
      other
              is ChatMessage &&
          runtimeType ==
              other.runtimeType &&
          id ==
              other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'ChatMessage{id: $id, content: $content, senderId: $senderId, type: $type}';
  }
}
