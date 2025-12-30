import 'package:get/get.dart';
import '../bindings/app_bindings.dart';
import '../views/screens/login_screen.dart';
import '../views/screens/chat_screen.dart';

/// App Routes Configuration
class AppRoutes {
  AppRoutes._();

  // Route names
  static const String login = '/login';
  static const String chat = '/chat';

  /// Get pages configuration
  static List<GetPage> get pages => [
    GetPage(name: login, page: () => const LoginScreen()),
    GetPage(name: chat, page: () => ChatScreen()),
  ];
}
