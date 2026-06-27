import 'package:dio/dio.dart';
import '../models/worker_model.dart';
import '../config/api_config.dart';
import 'storage_service.dart';

class WorkerAuthService {
  final Dio _dio;
  final StorageService _storageService;

  WorkerAuthService({
    Dio? dio,
    StorageService? storageService,
  })  : _dio = dio ?? Dio(
          BaseOptions(
            headers: {'Accept': 'application/json'},
          ),
        ),
        _storageService = storageService ?? StorageService();

  /// Login worker dengan ID karyawan atau nomor HP
  Future<WorkerAuthResponse> login({
    required String identifier, // ID karyawan atau nomor HP
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        '${ApiConfig.baseUrl}${ApiConfig.login}',
        data: {
          'email': identifier,
          'password': password,
        },
      );

      if (response.statusCode == 200) {
        final authResponse = WorkerAuthResponse.fromJson(response.data);
        
        // Simpan token dan worker data
        await _storageService.saveWorkerToken(authResponse.accessToken);
        await _storageService.saveWorkerData(authResponse.worker.toJson());
        
        return authResponse;
      } else {
        throw Exception('Login gagal: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        throw Exception('ID Karyawan atau password salah');
      } else if (e.response?.statusCode == 404) {
        throw Exception('Karyawan tidak ditemukan');
      }
      throw Exception('Gagal login: ${e.message}');
    } catch (e) {
      throw Exception('Terjadi kesalahan: $e');
    }
  }

  /// Update status ketersediaan worker
  Future<void> updateAvailabilityStatus(bool isAvailable) async {
    try {
      final token = await _storageService.getWorkerToken();
      if (token == null) {
        throw Exception('Token tidak ditemukan');
      }

      final response = await _dio.patch(
        '${ApiConfig.baseUrl}/api/worker/status',
        data: {'is_available': isAvailable},
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );

      if (response.statusCode != 200) {
        throw Exception('Gagal update status');
      }
    } on DioException catch (e) {
      throw Exception('Gagal update status: ${e.message}');
    }
  }

  /// Logout worker
  Future<void> logout() async {
    try {
      await _storageService.clearWorkerData();
    } catch (e) {
      throw Exception('Gagal logout: $e');
    }
  }

  /// Cek apakah worker sudah login
  Future<bool> isLoggedIn() async {
    final token = await _storageService.getWorkerToken();
    return token != null && token.isNotEmpty;
  }

  /// Get worker data dari storage
  Future<WorkerModel?> getWorkerData() async {
    final data = await _storageService.getWorkerData();
    if (data != null) {
      return WorkerModel.fromJson(data);
    }
    return null;
  }
}
