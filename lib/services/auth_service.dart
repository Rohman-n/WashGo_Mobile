import '../config/api_config.dart';
import '../models/auth_response.dart';
import '../models/user_model.dart';
import 'dio_client.dart';
import 'storage_service.dart';

class AuthService {
  final DioClient _dioClient = DioClient();
  final StorageService _storageService = StorageService();

  // Static initializer for Dio (called from main.dart)
  static void initializeDio() {
    // DioClient handles its own initialization
    // This is a placeholder for any global Dio setup
  }

  // Static method to get stored user data
  static Future<UserModel?> getUserData() async {
    final storage = StorageService();
    return await storage.getUser();
  }

  // Register
  Future<AuthResponse> register({
    required String fullName,
    required String phoneNumber,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    try {
      final response = await _dioClient.post(
        ApiConfig.register,
        data: {
          'name': fullName,
          'phone': phoneNumber,
          'email': email,
          'password': password,
          'password_confirmation': passwordConfirmation,
        },
      );

      final data = response.data;
      if (data is String) throw Exception("Server returns plain text: $data");
      final authResponse = AuthResponse.fromJson(data is Map ? (data['data'] ?? data) : {});
      
      // Save token and user data
      await _storageService.saveToken(authResponse.accessToken);
      await _storageService.saveUser(authResponse.user);
      
      return authResponse;
    } catch (e) {
      throw e.toString();
    }
  }

  // Login
  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dioClient.post(
        ApiConfig.login,
        data: {
          'email': email,
          'password': password,
        },
      );

      final data = response.data;
      if (data is String) throw Exception("Server returns plain text: $data");
      final authResponse = AuthResponse.fromJson(data is Map ? (data['data'] ?? data) : {});
      
      // Save token and user data
      await _storageService.saveToken(authResponse.accessToken);
      await _storageService.saveUser(authResponse.user);
      
      return authResponse;
    } catch (e) {
      throw e.toString();
    }
  }



  // Get Profile
  Future<UserModel> getProfile() async {
    try {
      final response = await _dioClient.get(ApiConfig.profile);
      final data = response.data;
      if (data is String) throw Exception("Server returns plain text: $data");
      final user = UserModel.fromJson(data is Map ? (data['data'] ?? data) : {});
      
      // Update stored user data
      await _storageService.saveUser(user);
      
      return user;
    } catch (e) {
      throw e.toString();
    }
  }

  // Logout
  Future<void> logout() async {
    try {
      await _dioClient.post(ApiConfig.logout);
    } catch (e) {
      // Continue with local logout even if API call fails
    } finally {
      await _storageService.clearAll();
    }
  }

  // Check if user is logged in
  Future<bool> isLoggedIn() async {
    return await _storageService.hasToken();
  }

  // Get current user
  Future<UserModel?> getCurrentUser() async {
    return await _storageService.getUser();
  }
}
