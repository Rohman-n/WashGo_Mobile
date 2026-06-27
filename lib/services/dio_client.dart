import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import '../config/api_config.dart';
import 'storage_service.dart';

class DioClient {
  static final DioClient _instance = DioClient._internal();
  factory DioClient() => _instance;
  
  late Dio _dio;
  final StorageService _storageService = StorageService();

  DioClient._internal() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConfig.baseUrl,
        connectTimeout: ApiConfig.connectTimeout,
        receiveTimeout: ApiConfig.receiveTimeout,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    // Accept bad certificates for local HTTPS development
    _dio.httpClientAdapter = IOHttpClientAdapter(
      createHttpClient: () {
        final client = HttpClient();
        client.badCertificateCallback =
            (X509Certificate cert, String host, int port) => true;
        return client;
      },
    );


    // Request Interceptor
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Add token to header
          final token = await _storageService.getToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          
          print('REQUEST[${options.method}] => PATH: ${options.path}');
          return handler.next(options);
        },
        onResponse: (response, handler) {
          print('RESPONSE[${response.statusCode}] => PATH: ${response.requestOptions.path}');
          if (response.data is String) {
            try {
              response.data = jsonDecode(response.data);
            } catch (_) {}
          }
          return handler.next(response);
        },
        onError: (error, handler) async {
          print('ERROR[${error.response?.statusCode}] => PATH: ${error.requestOptions.path}');
          print('DioError Type: ${error.type}');
          print('DioError Message: ${error.message}');
          print('DioError Inner: ${error.error}');
          
          // Handle 401 Unauthorized - Token expired
          if (error.response?.statusCode == 401) {
            await _storageService.clearToken();
            // You can add navigation to login page here
          }
          
          return handler.next(error);
        },
      ),
    );
  }

  Dio get dio => _dio;

  // GET Request
  Future<Response> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final response = await _dio.get(
        path,
        queryParameters: queryParameters,
        options: options,
      );
      return response;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // POST Request
  Future<Response> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final response = await _dio.post(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
      return response;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // PUT Request
  Future<Response> put(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final response = await _dio.put(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
      return response;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // DELETE Request
  Future<Response> delete(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final response = await _dio.delete(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
      return response;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // Error Handler
  String _handleError(DioException error) {
    String errorMessage = '';
    
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        errorMessage = 'Koneksi timeout. Silakan coba lagi.';
        break;
      case DioExceptionType.badResponse:
        errorMessage = _handleResponseError(error.response);
        break;
      case DioExceptionType.cancel:
        errorMessage = 'Request dibatalkan';
        break;
      case DioExceptionType.connectionError:
        errorMessage = 'Tidak ada koneksi internet';
        break;
      default:
        errorMessage = 'Terjadi kesalahan. Silakan coba lagi.';
    }
    
    return errorMessage;
  }

  String _handleResponseError(Response? response) {
    if (response == null) return 'Terjadi kesalahan pada server';
    
    switch (response.statusCode) {
      case 400:
        return response.data['message'] ?? 'Request tidak valid';
      case 401:
        if (response.requestOptions.path.contains('login')) {
          return response.data['message'] ?? 'Email atau password salah.';
        }
        return 'Sesi Anda telah berakhir. Silakan login kembali.';
      case 403:
        return 'Anda tidak memiliki akses';
      case 404:
        return 'Data tidak ditemukan';
      case 422:
        // Validation errors
        if (response.data['errors'] != null) {
          final errors = response.data['errors'] as Map<String, dynamic>;
          return errors.values.first[0];
        }
        return response.data['message'] ?? 'Data tidak valid';
      case 500:
        return 'Terjadi kesalahan pada server';
      default:
        return response.data['message'] ?? 'Terjadi kesalahan';
    }
  }
}
