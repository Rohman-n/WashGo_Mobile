class ApiConfig {
  // URL API Laravel - IP WiFi PC
  static const String baseUrl = 'http://192.168.18.238:8000';
  
  // Auth endpoints
  static const String register = '/api/auth/register';
  static const String login = '/api/auth/login';
  static const String logout = '/api/auth/logout';
  static const String profile = '/api/profile';
  
  // Banners
  static const String banners = '/api/banners';
  
  // Packages (Paket Layanan)
  static const String packages = '/api/paket-layanan';
  static String packageDetail(int id) => '/api/paket-layanan/$id';
  
  // Orders (Pesanan Pelanggan)
  static const String orders = '/api/pesanan';
  static String orderDetail(int id) => '/api/pesanan/$id';
  static String cancelOrder(int id) => '/api/orders/$id/cancel';
  static String orderPayment(int id) => '/api/orders/$id/payment';
  static String orderPaymentStatus(int id) => '/api/orders/$id/payment/status';
  static String orderReview(int id) => '/api/orders/$id/review';
  
  // Schedules
  static const String availableSchedules = '/api/schedules/available';
  
  // Timeout
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
}
