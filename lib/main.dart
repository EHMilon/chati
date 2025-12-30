import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'bindings/app_bindings.dart';
import 'routes/app_routes.dart';
import 'controllers/auth_controller.dart';
import 'controllers/chat_controller.dart';
import 'core/services/websocket_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppInitialization.initialize();
  runApp(const ChatiApp());
}

class ChatiApp extends StatelessWidget {
  const ChatiApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Chati - Real-time Chat',
      debugShowCheckedModeBanner: false,

      // Initial route
      initialRoute: AppRoutes.login,

      // Route configuration
      getPages: AppRoutes.pages,

      // Binding configuration is now handled in main.dart
      // initialBinding: AppBindings(),

      // Theme configuration
      theme: ThemeData(
        primarySwatch: Colors.blue,
        primaryColor: Colors.blue[600],
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black87,
          elevation: 0,
          centerTitle: false,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue[600],
            foregroundColor: Colors.white,
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          filled: true,
          fillColor: Colors.grey[50],
        ),
      ),

      // Unknown route handler
      unknownRoute: GetPage(name: '/404', page: () => const NotFoundPage()),

      // Localizations
      locale: const Locale('en', 'US'),

      // Fallback locale
      fallbackLocale: const Locale('en', 'US'),
    );
  }
}

/// Not Found Page for unknown routes
class NotFoundPage extends StatelessWidget {
  const NotFoundPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Page Not Found')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              '404 - Page Not Found',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'The page you are looking for does not exist.',
              style: TextStyle(fontSize: 16, color: Colors.grey[500]),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => Get.offNamed(AppRoutes.login),
              child: const Text('Go to Login'),
            ),
          ],
        ),
      ),
    );
  }
}

/// App initialization class
class AppInitialization {
  AppInitialization._();

  /// Initialize app dependencies
  static Future<void> initialize() async {
    // Initialize services
    Get.put<WebSocketService>(WebSocketService(), permanent: true);

    // Initialize controllers
    Get.put<AuthController>(AuthController(), permanent: true);
    Get.put<ChatController>(ChatController(), permanent: true);
  }
}
