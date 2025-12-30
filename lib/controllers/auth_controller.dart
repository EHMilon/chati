import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/app_constants.dart';
import '../models/user.dart';
import '../core/services/websocket_service.dart';
import 'chat_controller.dart';

/// Authentication Controller for managing user login/logout
class AuthController extends GetxController {
  static AuthController get instance => Get.find<AuthController>();

  final currentUser = Rx<User?>(null);
  final isLoggedIn = false.obs;
  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    _loadUserFromStorage();
  }

  /// Load user data from local storage
  Future<void> _loadUserFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getString(AppConstants.userIdKey);
      final username = prefs.getString(AppConstants.usernameKey);

      if (userId != null && username != null) {
        final user = User(id: userId, username: username, isOnline: true);
        currentUser.value = user;
        isLoggedIn.value = true;

        // Set current user in WebSocket service
        WebSocketService.instance.setCurrentUser(user);
      }
    } catch (e) {
      print('Error loading user from storage: $e');
    }
  }

  /// Login user
  Future<bool> login(String username) async {
    if (username.trim().isEmpty) {
      return false;
    }

    if (username.length < AppConstants.minUsernameLength) {
      return false;
    }

    if (username.length > AppConstants.maxUsernameLength) {
      return false;
    }

    isLoading.value = true;

    try {
      // Create new user
      final user = User.create(username: username.trim());

      // Save to local storage
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(AppConstants.userIdKey, user.id);
      await prefs.setString(AppConstants.usernameKey, user.username);

      // Update state
      currentUser.value = user;
      isLoggedIn.value = true;

      // Set current user in WebSocket service
      WebSocketService.instance.setCurrentUser(user);

      print('--- AuthController: About to initialize ChatController and connect ---');

      // Initialize ChatController and connect to the server
      final chatController = ChatController.instance;
      print('--- AuthController: ChatController initialized ---');
      final connectResult = await chatController.connectToServer(user.username);
      print('--- AuthController: connectToServer returned: $connectResult ---');

      return connectResult;
    } catch (e) {
      print('Error during login: $e');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  /// Logout user
  Future<void> logout() async {
    try {
      // Disconnect from WebSocket
      await WebSocketService.instance.disconnect();

      // Clear local storage
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(AppConstants.userIdKey);
      await prefs.remove(AppConstants.usernameKey);

      // Clear state
      currentUser.value = null;
      isLoggedIn.value = false;

      // Clear WebSocket service data
      WebSocketService.instance.clearMessages();
      WebSocketService.instance.clearUsers();
    } catch (e) {
      print('Error during logout: $e');
    }
  }

  /// Check if username is valid
  bool isValidUsername(String username) {
    if (username.trim().isEmpty) {
      return false;
    }

    if (username.length < AppConstants.minUsernameLength) {
      return false;
    }

    if (username.length > AppConstants.maxUsernameLength) {
      return false;
    }

    // Check for valid characters (alphanumeric and underscore)
    final RegExp validChars = RegExp(r'^[a-zA-Z0-9_]+$');
    return validChars.hasMatch(username.trim());
  }

  /// Get username validation error message
  String? getUsernameError(String username) {
    if (username.trim().isEmpty) {
      return 'Username is required';
    }

    if (username.length < AppConstants.minUsernameLength) {
      return 'Username must be at least ${AppConstants.minUsernameLength} characters';
    }

    if (username.length > AppConstants.maxUsernameLength) {
      return 'Username must be less than ${AppConstants.maxUsernameLength} characters';
    }

    final RegExp validChars = RegExp(r'^[a-zA-Z0-9_]+$');
    if (!validChars.hasMatch(username.trim())) {
      return 'Username can only contain letters, numbers, and underscores';
    }

    return null;
  }

  /// Get current username
  String? get currentUsername => currentUser.value?.username;

  /// Get current user ID
  String? get currentUserId => currentUser.value?.id;

  /// Check if user is logged in
  bool get isAuthenticated => isLoggedIn.value && currentUser.value != null;
}
