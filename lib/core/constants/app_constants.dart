import 'package:flutter/foundation.dart' show kIsWeb;

/// App Constants
class AppConstants {
  AppConstants._();

  // WebSocket Configuration
  // For Android/Web: Use your computer's IP address instead of localhost
  // Your computer's IP address: 192.168.0.107
  static const String websocketUrl =
      kIsWeb ? 'ws://localhost:8080' : 'ws://192.168.0.107:8080';
  static const Duration connectionTimeout = Duration(seconds: 10);
  static const Duration heartbeatInterval = Duration(seconds: 30);

  // UI Constants
  static const double defaultPadding = 16.0;
  static const double messageBubblePadding = 12.0;
  static const double borderRadius = 16.0;
  static const double messageMaxWidth = 280.0;

  // Animation Durations
  static const Duration messageAnimationDuration = Duration(milliseconds: 300);
  static const Duration connectionAnimationDuration = Duration(milliseconds: 500);

  // Message Types
  static const String textMessage = 'text';
  static const String imageMessage = 'image';
  static const String fileMessage = 'file';

  // Connection States
  static const String disconnected = 'disconnected';
  static const String connecting = 'connecting';
  static const String connected = 'connected';
  static const String reconnecting = 'reconnecting';
  static const String error = 'error';

  // Message Status
  static const String pending = 'pending';
  static const String sent = 'sent';
  static const String delivered = 'delivered';
  static const String read = 'read';

  // Local Storage Keys
  static const String userIdKey = 'user_id';
  static const String usernameKey = 'username';
  static const String tokenKey = 'auth_token';

  // Validation
  static const int minUsernameLength = 3;
  static const int maxMessageLength = 1000;
  static const int maxUsernameLength = 20;
}
