import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/chat_controller.dart';
import '../../controllers/auth_controller.dart';
import '../../models/chat_message.dart';
import '../../models/user.dart';
import '../../routes/app_routes.dart';
import '../widgets/message_bubble.dart';
import '../widgets/user_list_item.dart';

/// Main Chat Screen
class ChatScreen extends GetView<ChatController> {
  const ChatScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final messageController = TextEditingController();

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Chati'),
            Obx(
              () => Text(
                controller.connectionStatusText,
                style: TextStyle(
                  fontSize: 12,
                  color: _getConnectionColor(controller.connectionState.value),
                ),
              ),
            ),
          ],
        ),
        actions: [
          // Online Users Counter
          Obx(
            () => Container(
              margin: const EdgeInsets.only(right: 16),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.circle,
                    size: 8,
                    color: _getConnectionColor(
                      controller.connectionState.value,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${controller.onlineUserCount}',
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
          // Logout Button
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _handleLogout,
            tooltip: 'Logout',
          ),
        ],
      ),
      body: Column(
        children: [
          // Users Panel
          _buildUsersPanel(),

          // Messages Area
          Expanded(
            child: Obx(() {
              if (controller.messages.isEmpty) {
                return _buildEmptyState();
              }
              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: controller.messages.length,
                itemBuilder: (context, index) {
                  final message = controller.messages[index];
                  return MessageBubble(
                    message: message,
                    isMine:
                        message.senderId == AuthController.instance.currentUserId,
                  );
                },
              );
            }),
          ),

          // Message Input
          _buildMessageInput(messageController),
        ],
      ),
    );
  }

  /// Build users panel
  Widget _buildUsersPanel() {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          const Icon(Icons.people, color: Colors.grey),
          const SizedBox(width: 8),
          const Text('Users:', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(width: 8),
          Expanded(
            child: Obx(() {
              if (controller.users.isEmpty) {
                return const Text(
                  'No users connected',
                  style: TextStyle(color: Colors.grey),
                );
              }
              return ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: controller.users.length,
                itemBuilder: (context, index) {
                  final user = controller.users[index];
                  return UserListItem(user: user);
                },
              );
            }),
          ),
        ],
      ),
    );
  }

  /// Build empty state
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.chat_bubble_outline,
            size: 80,
            color: Colors.grey.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            controller.getWelcomeMessage(),
            style: TextStyle(fontSize: 18, color: Colors.grey[600]),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Start the conversation!',
            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  /// Build message input
  Widget _buildMessageInput(TextEditingController messageController) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        border: Border(top: BorderSide(color: Colors.grey[300]!)),
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: messageController,
                decoration: InputDecoration(
                  hintText: 'Type a message...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
                maxLines: null,
                textInputAction: TextInputAction.send,
                onChanged: controller.onMessageChanged,
                onSubmitted: (_) => _sendMessage(messageController),
              ),
            ),
            const SizedBox(width: 8),
            Obx(
              () => Container(
                decoration: const BoxDecoration(
                  color: Colors.blue,
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: const Icon(Icons.send, color: Colors.white),
                  onPressed:
                      controller.canSendMessage ? () => _sendMessage(messageController) : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Send message
  void _sendMessage(TextEditingController messageController) {
    if (controller.canSendMessage) {
      controller.sendMessage();
      messageController.clear();
      // Focus back to input
      FocusScope.of(Get.context!).requestFocus(FocusNode());
    }
  }

  /// Handle logout
  void _handleLogout() {
    Get.dialog(
      AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              Get.back();
              await AuthController.instance.logout();
              Get.offNamed(AppRoutes.login);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  /// Get connection status color
  Color _getConnectionColor(String state) {
    switch (state) {
      case 'connected':
        return Colors.green;
      case 'connecting':
      case 'reconnecting':
        return Colors.orange;
      case 'disconnected':
        return Colors.grey;
      case 'error':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
