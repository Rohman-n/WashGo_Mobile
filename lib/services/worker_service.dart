import 'package:dio/dio.dart';
import '../config/api_config.dart';
import '../models/order.dart';
import '../models/worker_model.dart';
import 'storage_service.dart';

class WorkerService {
  final Dio _dio;
  final StorageService _storageService;

  WorkerService({
    Dio? dio,
    StorageService? storageService,
  })  : _dio = dio ?? Dio(
          BaseOptions(
            baseUrl: ApiConfig.baseUrl,
            connectTimeout: const Duration(seconds: 30),
            receiveTimeout: const Duration(seconds: 30),
            headers: {
              'Accept': 'application/json',
            },
          ),
        ),
        _storageService = storageService ?? StorageService();

  Dio get dio => _dio;

  Future<Options> _getAuthOptions() async {
    final token = await _storageService.getWorkerToken();
    return Options(
      headers: {'Authorization': 'Bearer $token'},
    );
  }

  // ===== STATS =====

  /// Dapatkan statistik hari ini
  /// GET /api/worker/stats/today
  Future<WorkerDailyStats> getTodayStats() async {
    try {
      final options = await _getAuthOptions();
      final response = await _dio.get(
        '/api/worker/stats/today',
        options: options,
      );

      if (response.statusCode == 200) {
        final rawData = response.data;
        if (rawData is String) throw Exception("Server returns plain text: $rawData");
        final data = rawData is Map ? (rawData['data'] ?? rawData) : rawData;
        return WorkerDailyStats.fromJson(data);
      }
      return WorkerDailyStats(doneCount: 0, activeCount: 0, todayEarnings: 0);
    } catch (e) {
      print('Error getting today stats: $e');
      return WorkerDailyStats(doneCount: 0, activeCount: 0, todayEarnings: 0);
    }
  }

  /// Get stats by period
  /// GET /api/worker/stats?period={period}
  Future<Map<String, dynamic>> getStatsByPeriod(String period) async {
    try {
      final options = await _getAuthOptions();
      final response = await _dio.get(
        '/api/worker/stats',
        queryParameters: {'period': period},
        options: options,
      );

      if (response.statusCode == 200) {
        final rawData = response.data;
        if (rawData is String) throw Exception("Server returns plain text");
        return rawData is Map ? (rawData['data'] ?? rawData) : (rawData ?? {});
      }
      return {};
    } catch (e) {
      print('Error getting stats by period: $e');
      return {};
    }
  }

  // ===== ORDERS =====

  /// Dapatkan list pesanan
  /// GET /api/karyawan/pesanan
  Future<List<Map<String, dynamic>>> getOrders() async {
    try {
      final options = await _getAuthOptions();
      final response = await _dio.get(
        '/api/karyawan/pesanan',
        options: options,
      );

      if (response.statusCode == 200) {
        final rawData = response.data;
        if (rawData is String) throw Exception("Server returns plain text");
        final List data = rawData is List ? rawData : (rawData is Map ? (rawData['data'] ?? []) : []);
        return data.cast<Map<String, dynamic>>();
      }
      return [];
    } catch (e) {
      print('Error getting orders: $e');
      return [];
    }
  }

  // Wrapper untuk old methods
  Future<List<Map<String, dynamic>>> getTodayOrders() => getOrders();
  Future<List<Map<String, dynamic>>> getOrdersByPeriod(String period, {int page = 1}) => getOrders();

  /// Terima pesanan
  /// POST /api/karyawan/pesanan/{id}/terima
  Future<void> acceptOrder(String orderId) async {
    try {
      final options = await _getAuthOptions();
      final response = await _dio.post(
        '/api/karyawan/pesanan/$orderId/terima',
        options: options,
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception('Gagal menerima pesanan');
      }
    } catch (e) {
      throw Exception('Error accepting order: $e');
    }
  }

  /// Tolak pesanan (Mocked, karena belum ada di Laravel)
  Future<void> rejectOrder(String orderId) async {
    // Tidak ada endpoint reject di laravel, biarkan sukses saja atau throw exception.
    print('Reject order is not supported in backend yet.');
  }

  /// Update status ketersediaan karyawan (Mocked)
  Future<bool> updateAvailability(bool isAvailable) async {
    return true; // Belum ada di laravel backend
  }

  /// Get detail pesanan
  Future<Order?> getOrderDetail(String orderId) async {
    try {
      final orders = await getOrders();
      final orderMap = orders.firstWhere(
        (o) => o['id'].toString() == orderId.toString(),
        orElse: () => <String, dynamic>{},
      );
      if (orderMap.isNotEmpty) {
        return Order.fromJson(orderMap);
      }
      return null;
    } catch (e) {
      print('Error getting order detail: $e');
      return null;
    }
  }

  /// Update status pesanan
  /// POST /api/karyawan/pesanan/{id}/status
  Future<bool> updateOrderStatus(int orderId, String status) async {
    try {
      final options = await _getAuthOptions();
      final response = await _dio.post(
        '/api/karyawan/pesanan/$orderId/status',
        data: {'status': status},
        options: options,
      );

      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      print('Error updating order status: $e');
      return false;
    }
  }

  /// Update status ke "Berangkat" -> "dalam_perjalanan"
  Future<bool> updateOrderDeparture(int orderId) async {
    return await updateOrderStatus(orderId, 'dalam_perjalanan');
  }

  /// Update status ke "Tiba di Lokasi" -> "tiba"
  Future<bool> updateOrderArrived(int orderId) async {
    return await updateOrderStatus(orderId, 'tiba');
  }

  /// Update status ke "Mulai Pengerjaan" -> (Bisa ditiadakan atau dimapping ke 'tiba')
  Future<bool> updateOrderStartWork(int orderId) async {
    return true; // Tidak ada di backend laravel, mock success
  }

  /// Update status ke "Selesai" -> "selesai"
  Future<bool> updateOrderComplete(int orderId) async {
    return await updateOrderStatus(orderId, 'selesai');
  }
}
