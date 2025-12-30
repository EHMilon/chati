import 'package:flutter/material.dart';
import '../../models/chat_message.dart';

/// Message Bubble Widget for displaying chat messages
class MessageBubble extends StatelessWidget {
  final ChatMessage message;
  final bool isMine;
  final VoidCallback? onTap;

  const MessageBubble({
    Key? key,
    required this.message,
    required this.isMine,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(
          bottom: 8,
          left: isMine ? 60 : 0,
          right: isMine ? 0 : 60,
        ),
        child: Row(
          mainAxisAlignment:
              isMine ? MainAxisAlignment.end : MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (!isMine) ...[
              _buildAvatar(),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: _buildMessageBubble(context),
            ),
            if (isMine) ...[
              const SizedBox(width: 8),
              _buildStatusIcon(),
            ],
          ],
        ),
      ),
    );
  }

  /// Build message bubble
  Widget _buildMessageBubble(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isMine ? Colors.blue[500] : Colors.grey[200],
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(16),
          topRight: const Radius.circular(16),
          bottomLeft: isMine ? const Radius.circular(16) : const Radius.circular(4),
          bottomRight: isMine ? const Radius.circular(4) : const Radius.circular(16),
        ),
      ),
      child: Column(
        crossAxisAlignment:
            isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          if (!isMine && message.senderName != null) ...[
            Text(
              message.senderName!,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.blue[700],
              ),
            ),
            const SizedBox(height: 2),
          ],
          Text(
            message.content,
            style: TextStyle(
              color: isMine ? Colors.white : Colors.black87,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                message.formattedTime,
                style: TextStyle(
                  fontSize: 11,
                  color: isMine ? Colors.white70 : Colors.grey[600],
                ),
              ),
              if (isMine) ...[
                const SizedBox(width: 4),
                _buildStatusIcon(),
              ],
            ],
          ),
        ],
      ),
    );
  }

  /// Build user avatar
  Widget _buildAvatar() {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: Colors.blue[400],
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          message.senderName?.substring(0, 1).toUpperCase() ?? '?',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  /// Build status icon
  Widget _buildStatusIcon() {
    IconData icon;
    Color color;

    switch (message.status) {
      case 'pending':
        icon = Icons.schedule;
        color = Colors.white70;
        break;
      case 'sent':
        icon = Icons.check;
        color = Colors.white70;
        break;
      case 'delivered':
        icon = Icons.done_all;
        color = Colors.white70;
        break;
      case 'read':
        icon = Icons.done_all;
        color = Colors.white;
        break;
      default:
        icon = Icons.error;
        color = Colors.red;
    }

    return Icon(
      icon,
      size: 14,
      color: color,
    );
  }
}
