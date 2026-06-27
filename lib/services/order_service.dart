import 'package:dio/dio.dart';
import '../models/order.dart';
import '../models/review.dart';
import '../models/schedule_order_model.dart';
import '../models/package.dart';
import '../models/banner.dart';
import '../config/api_config.dart';
import 'dio_client.dart';

class OrderService {
  static final DioClient _dio = DioClient();

  /// Ambil daftar pesanan dengan filter status
  /// status: 'active', 'completed', 'cancelled'
  static Future<({bool success, List<Order> orders, String message})> getOrderHistory({
    required String status,
    required int page,
    int perPage = 20,
  }) async {
    try {
      final response = await _dio.get(
        '${ApiConfig.baseUrl}${ApiConfig.orders}',
        queryParameters: {
          'status': status,
          'page': page,
          'per_page': perPage,
        },
      );

      if (response.statusCode == 200) {
        final data = response.data;
        final List<dynamic> ordersData = data is List ? data : (data['data'] ?? []);
        final orders = ordersData
            .map((order) => Order.fromJson(order as Map<String, dynamic>))
            .toList();

        return (
          success: true,
          orders: orders,
          message: 'Berhasil mengambil data pesanan',
        );
      }

      return (
        success: false,
        orders: <Order>[],
        message: 'Gagal mengambil data pesanan',
      );
    } catch (e) {
      return (
        success: false,
        orders: <Order>[],
        message: e is DioException ? (e.toString()) : e.toString(),
      );
    }
  }

  /// Ambil detail pesanan berdasarkan ID
  static Future<({bool success, Order? order, String message})> getOrderDetail(int orderId) async {
    try {
      final response = await _dio.get('${ApiConfig.baseUrl}${ApiConfig.orderDetail(orderId)}');

      if (response.statusCode == 200) {
        final data = response.data;
        if (data is String) throw Exception('Format response tidak valid (String)');
        final Map<String, dynamic> mapData = data is Map<String, dynamic> ? data : {};
        final orderData = mapData.containsKey('data') ? mapData['data'] : mapData;
        final order = Order.fromJson(orderData as Map<String, dynamic>);
        return (
          success: true,
          order: order,
          message: 'Berhasil mengambil detail pesanan',
        );
      }

      return (
        success: false,
        order: null,
        message: 'Gagal mengambil detail pesanan',
      );
    } catch (e) {
      return (
        success: false,
        order: null,
        message: e.toString(),
      );
    }
  }

  /// Pesan ulang (duplicate order)
  static Future<({bool success, Order? order, String message})> reorderOrder(int orderId) async {
    try {
      final response = await _dio.post('${ApiConfig.baseUrl}${ApiConfig.orderDetail(orderId)}/reorder');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        if (data is String) throw Exception('Format response tidak valid (String)');
        final Map<String, dynamic> mapData = data is Map<String, dynamic> ? data : {};
        final orderData = mapData.containsKey('data') ? mapData['data'] : mapData;
        final order = Order.fromJson(orderData as Map<String, dynamic>);
        return (
          success: true,
          order: order,
          message: 'Pesanan berhasil dibuat ulang',
        );
      }

      return (
        success: false,
        order: null,
        message: 'Gagal membuat pesanan ulang',
      );
    } catch (e) {
      return (
        success: false,
        order: null,
        message: e.toString(),
      );
    }
  }

  /// Kirim ulasan untuk pesanan
  static Future<({bool success, Review? review, String message})> submitReview({
    required int orderId,
    required int rating,
    required String? comment,
    required List<String> tags,
  }) async {
    try {
      final response = await _dio.post(
        '${ApiConfig.baseUrl}${ApiConfig.orderDetail(orderId)}/review',
        data: {
          'rating': rating,
          'comment': comment,
          'tags': tags,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        if (data is String) throw Exception('Format response tidak valid (String)');
        final Map<String, dynamic> mapData = data is Map<String, dynamic> ? data : {};
        final reviewData = mapData.containsKey('data') ? mapData['data'] : mapData;
        final review = Review.fromJson(reviewData as Map<String, dynamic>);
        return (
          success: true,
          review: review,
          message: 'Ulasan berhasil dikirim',
        );
      }

      return (
        success: false,
        review: null,
        message: 'Gagal mengirim ulasan',
      );
    } catch (e) {
      return (
        success: false,
        review: null,
        message: e.toString(),
      );
    }
  }

  /// Ambil ulasan untuk pesanan
  static Future<({bool success, Review? review, String message})> getOrderReview(int orderId) async {
    try {
      final response = await _dio.get('${ApiConfig.baseUrl}${ApiConfig.orderDetail(orderId)}/review');

      if (response.statusCode == 200) {
        final data = response.data;
        if (data is String) throw Exception('Format response tidak valid (String)');
        final Map<String, dynamic> mapData = data is Map<String, dynamic> ? data : {};
        final reviewData = mapData.containsKey('data') ? mapData['data'] : mapData;
        final review = Review.fromJson(reviewData as Map<String, dynamic>);
        return (
          success: true,
          review: review,
          message: 'Berhasil mengambil ulasan',
        );
      }

      return (
        success: false,
        review: null,
        message: 'Ulasan tidak ditemukan',
      );
    } catch (e) {
      return (
        success: false,
        review: null,
        message: e.toString(),
      );
    }
  }

  /// Batalkan pesanan
  static Future<({bool success, String message})> cancelOrder(int orderId) async {
    try {
      final response = await _dio.delete('${ApiConfig.baseUrl}${ApiConfig.orderDetail(orderId)}/cancel');

      if (response.statusCode == 200) {
        return (
          success: true,
          message: 'Pesanan berhasil dibatalkan',
        );
      }

      return (
        success: false,
        message: 'Gagal membatalkan pesanan',
      );
    } catch (e) {
      return (
        success: false,
        message: e.toString(),
      );
    }
  }

  /// Buat pesanan baru
  static Future<({
    bool success,
    OrderResponse? orderResponse,
    String message,
  })> createOrder(OrderRequest orderRequest) async {
    try {
      final response = await _dio.post(
        '${ApiConfig.baseUrl}${ApiConfig.orders}',
        data: orderRequest.toJson(),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        if (data is String) {
           throw Exception("Server mengembalikan String, bukan JSON. Output: ${data.length > 50 ? data.substring(0, 50) + '...' : data}");
        }
        
        final Map<String, dynamic> mapData = data is Map<String, dynamic> ? data : {};
        final orderData = mapData.containsKey('data') ? mapData['data'] : mapData;
        
        final orderResponse = OrderResponse.fromJson(
          orderData as Map<String, dynamic>,
        );
        return (
          success: true,
          orderResponse: orderResponse,
          message: 'Pesanan berhasil dibuat',
        );
      }

      return (
        success: false,
        orderResponse: null,
        message: 'Gagal membuat pesanan',
      );
    } catch (e) {
      return (
        success: false,
        orderResponse: null,
        message: e.toString(),
      );
    }
  }

  /// Ambil daftar paket layanan dengan filter tipe kendaraan
  /// vehicle_type: 'all', 'mobil', 'motor', 'truck'
  static Future<({
    bool success,
    List<Package> packages,
    String message,
  })> getPackages({String vehicleType = 'all'}) async {
    try {
      final queryParams = <String, dynamic>{};
      if (vehicleType != 'all') {
        queryParams['vehicle_type'] = vehicleType;
      }

      final response = await _dio.get(
        '${ApiConfig.baseUrl}${ApiConfig.packages}',
        queryParameters: queryParams.isNotEmpty ? queryParams : null,
      );

      if (response.statusCode == 200) {
        final data = response.data;
        final List<dynamic> packagesData = data is List ? data : (data['data'] ?? []);
        final packages = packagesData
            .map((p) => Package.fromJson(p as Map<String, dynamic>))
            .toList();

        return (
          success: true,
          packages: packages,
          message: 'Berhasil mengambil daftar paket',
        );
      }

      return (
        success: false,
        packages: <Package>[],
        message: 'Gagal mengambil daftar paket',
      );
    } catch (e) {
      return (
        success: false,
        packages: <Package>[],
        message: e is DioException ? (e.toString()) : e.toString(),
      );
    }
  }

  /// Ambil detail paket layanan berdasarkan ID
  static Future<({
    bool success,
    Package? package,
    String message,
  })> getPackageDetail(int packageId) async {
    try {
      final response = await _dio.get('${ApiConfig.baseUrl}${ApiConfig.packageDetail(packageId)}');

      if (response.statusCode == 200) {
        final data = response.data;
        if (data is String) throw Exception('Format response tidak valid (String)');
        final Map<String, dynamic> mapData = data is Map<String, dynamic> ? data : {};
        final packageData = mapData.containsKey('data') ? mapData['data'] : mapData;
        
        final package = Package.fromJson(
          packageData as Map<String, dynamic>,
        );
        return (
          success: true,
          package: package,
          message: 'Berhasil mengambil detail paket',
        );
      }

      return (
        success: false,
        package: null,
        message: 'Gagal mengambil detail paket',
      );
    } catch (e) {
      return (
        success: false,
        package: null,
        message: e.toString(),
      );
    }
  }

  /// Ambil daftar banner promo
  static Future<({
    bool success,
    List<Banner> banners,
    String message,
  })> getBanners() async {
    try {
      final response = await _dio.get('${ApiConfig.baseUrl}${ApiConfig.banners}');

      if (response.statusCode == 200) {
        final data = response.data;
        final List<dynamic> bannersData = data is List ? data : (data['data'] ?? []);
        final banners = bannersData
            .map((b) => Banner.fromJson(b as Map<String, dynamic>))
            .toList();

        return (
          success: true,
          banners: banners,
          message: 'Berhasil mengambil banner',
        );
      }

      return (
        success: false,
        banners: <Banner>[],
        message: 'Gagal mengambil banner',
      );
    } catch (e) {
      return (
        success: false,
        banners: <Banner>[],
        message: e is DioException ? (e.toString()) : e.toString(),
      );
    }
  }

  /// Ambil daftar pesanan aktif
  static Future<({
    bool success,
    List<Order> orders,
    String message,
  })> getActiveOrders() async {
    try {
      final response = await _dio.get(
        '${ApiConfig.baseUrl}${ApiConfig.orders}',
        queryParameters: {'status': 'active'},
      );

      if (response.statusCode == 200) {
        final data = response.data;
        final List<dynamic> ordersData = data is List ? data : (data['data'] ?? []);
        final orders = ordersData
            .map((o) => Order.fromJson(o as Map<String, dynamic>))
            .toList();

        return (
          success: true,
          orders: orders,
          message: 'Berhasil mengambil pesanan aktif',
        );
      }

      return (
        success: false,
        orders: <Order>[],
        message: 'Gagal mengambil pesanan aktif',
      );
    } catch (e) {
      return (
        success: false,
        orders: <Order>[],
        message: e is DioException ? (e.toString()) : e.toString(),
      );
    }
  }

  /// Ambil daftar paket populer
  static Future<({
    bool success,
    List<Package> packages,
    String message,
  })> getPopularPackages() async {
    try {
      final response = await _dio.get(
        '${ApiConfig.baseUrl}${ApiConfig.packages}',
        queryParameters: {'popular': true},
      );

      if (response.statusCode == 200) {
        final data = response.data;
        final List<dynamic> packagesData = data is List ? data : (data['data'] ?? []);
        final packages = packagesData
            .map((p) => Package.fromJson(p as Map<String, dynamic>))
            .toList();

        return (
          success: true,
          packages: packages,
          message: 'Berhasil mengambil paket populer',
        );
      }

      return (
        success: false,
        packages: <Package>[],
        message: 'Gagal mengambil paket populer',
      );
    } catch (e) {
      return (
        success: false,
        packages: <Package>[],
        message: e is DioException ? (e.toString()) : e.toString(),
      );
    }
  }
}
