import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/user_model.dart';

class StorageService {
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  SharedPreferences? _prefs;

  StorageService._internal();

  // Initialize SharedPreferences
  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  // Token Management (Secure Storage)
  static const String _tokenKey = 'auth_token';
  static const String _workerTokenKey = 'worker_auth_token';
  
  Future<void> saveToken(String token) async {
    await _secureStorage.write(key: _tokenKey, value: token);
  }

  Future<String?> getToken() async {
    return await _secureStorage.read(key: _tokenKey);
  }

  Future<void> clearToken() async {
    await _secureStorage.delete(key: _tokenKey);
  }

  Future<bool> hasToken() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  // Worker Token Management
  Future<void> saveWorkerToken(String token) async {
    await _secureStorage.write(key: _workerTokenKey, value: token);
  }

  Future<String?> getWorkerToken() async {
    final token = await _secureStorage.read(key: _workerTokenKey);
    if (token != null && token.isNotEmpty) return token;
    return await getToken();
  }

  Future<void> clearWorkerToken() async {
    await _secureStorage.delete(key: _workerTokenKey);
  }

  Future<bool> hasWorkerToken() async {
    final token = await getWorkerToken();
    return token != null && token.isNotEmpty;
  }

  // User Data Management (SharedPreferences)
  static const String _userKey = 'user_data';
  static const String _workerKey = 'worker_data';
  
  Future<void> saveUser(UserModel user) async {
    await init();
    await _prefs?.setString(_userKey, jsonEncode(user.toJson()));
  }

  Future<UserModel?> getUser() async {
    await init();
    final userJson = _prefs?.getString(_userKey);
    if (userJson != null) {
      return UserModel.fromJson(jsonDecode(userJson));
    }
    return null;
  }

  Future<void> clearUser() async {
    await init();
    await _prefs?.remove(_userKey);
  }

  // Worker Data Management
  Future<void> saveWorkerData(Map<String, dynamic> workerData) async {
    await init();
    await _prefs?.setString(_workerKey, jsonEncode(workerData));
  }

  Future<Map<String, dynamic>?> getWorkerData() async {
    await init();
    final workerJson = _prefs?.getString(_workerKey);
    if (workerJson != null) {
      return jsonDecode(workerJson);
    }
    return null;
  }

  Future<void> clearWorkerData() async {
    await clearWorkerToken();
    await init();
    await _prefs?.remove(_workerKey);
  }

  // Clear all data (Logout)
  Future<void> clearAll() async {
    await clearToken();
    await clearUser();
    await init();
    await _prefs?.clear();
  }

  // Other preferences
  Future<void> setString(String key, String value) async {
    await init();
    await _prefs?.setString(key, value);
  }

  Future<String?> getString(String key) async {
    await init();
    return _prefs?.getString(key);
  }

  Future<void> setBool(String key, bool value) async {
    await init();
    await _prefs?.setBool(key, value);
  }

  Future<bool?> getBool(String key) async {
    await init();
    return _prefs?.getBool(key);
  }

  Future<void> setInt(String key, int value) async {
    await init();
    await _prefs?.setInt(key, value);
  }

  Future<int?> getInt(String key) async {
    await init();
    return _prefs?.getInt(key);
  }
}
