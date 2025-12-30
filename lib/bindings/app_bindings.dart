import 'package:get/get.dart';
import '../core/services/websocket_service.dart';
import '../controllers/auth_controller.dart';
import '../controllers/chat_controller.dart';

/// App Bindings for dependency injection
class AppBindings extends Bindings {
  @override
  void dependencies() {
    // Register services
    Get.put<WebSocketService>(WebSocketService(), permanent: true);

    // Register controllers
    Get.put<AuthController>(AuthController(), permanent: true);
    // ChatController will be initialized dynamically after login
  }
}
