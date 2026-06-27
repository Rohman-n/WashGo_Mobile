class WorkerModel {
  final String id;
  final String name;
  final String phone;
  final String? email;
  final bool isAvailable;
  final double? rating;
  final int totalOrders;
  final String? profilePhoto;

  WorkerModel({
    required this.id,
    required this.name,
    required this.phone,
    this.email,
    required this.isAvailable,
    this.rating,
    required this.totalOrders,
    this.profilePhoto,
  });

  factory WorkerModel.fromJson(Map<String, dynamic> json) {
    return WorkerModel(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? '',
      phone: json['phone'] ?? '',
      email: json['email'],
      isAvailable: json['is_available'] ?? false,
      rating: json['rating'] != null ? double.tryParse(json['rating'].toString()) : null,
      totalOrders: json['total_orders'] ?? 0,
      profilePhoto: json['profile_photo'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'is_available': isAvailable,
      'rating': rating,
      'total_orders': totalOrders,
      'profile_photo': profilePhoto,
    };
  }

  WorkerModel copyWith({
    String? id,
    String? name,
    String? phone,
    String? email,
    bool? isAvailable,
    double? rating,
    int? totalOrders,
    String? profilePhoto,
  }) {
    return WorkerModel(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      isAvailable: isAvailable ?? this.isAvailable,
      rating: rating ?? this.rating,
      totalOrders: totalOrders ?? this.totalOrders,
      profilePhoto: profilePhoto ?? this.profilePhoto,
    );
  }
}

class WorkerAuthResponse {
  final String accessToken;
  final WorkerModel worker;

  WorkerAuthResponse({
    required this.accessToken,
    required this.worker,
  });

  factory WorkerAuthResponse.fromJson(Map<String, dynamic> json) {
    return WorkerAuthResponse(
      accessToken: json['token'] ?? json['access_token'] ?? '',
      worker: WorkerModel.fromJson(json['user'] ?? json['worker'] ?? {}),
    );
  }
}

class WorkerDailyStats {
  final int doneCount;
  final int activeCount;
  final double todayEarnings;

  WorkerDailyStats({
    required this.doneCount,
    required this.activeCount,
    required this.todayEarnings,
  });

  factory WorkerDailyStats.fromJson(Map<String, dynamic> json) {
    return WorkerDailyStats(
      doneCount: json['done_count'] ?? 0,
      activeCount: json['active_count'] ?? 0,
      todayEarnings: json['today_earnings'] != null 
          ? double.tryParse(json['today_earnings'].toString()) ?? 0.0
          : 0.0,
    );
  }
}

class IncomingOrderData {
  final String orderId;
  final String customerName;
  final String packageName;
  final double distance;
  final DateTime orderTime;
  final String address;
  final double latitude;
  final double longitude;

  IncomingOrderData({
    required this.orderId,
    required this.customerName,
    required this.packageName,
    required this.distance,
    required this.orderTime,
    required this.address,
    required this.latitude,
    required this.longitude,
  });

  factory IncomingOrderData.fromJson(Map<String, dynamic> json) {
    return IncomingOrderData(
      orderId: json['order_id']?.toString() ?? '',
      customerName: json['customer_name'] ?? '',
      packageName: json['package_name'] ?? '',
      distance: json['distance'] != null 
          ? double.tryParse(json['distance'].toString()) ?? 0.0
          : 0.0,
      orderTime: json['order_time'] != null 
          ? DateTime.parse(json['order_time'])
          : DateTime.now(),
      address: json['address'] ?? '',
      latitude: json['latitude'] != null 
          ? double.tryParse(json['latitude'].toString()) ?? 0.0
          : 0.0,
      longitude: json['longitude'] != null 
          ? double.tryParse(json['longitude'].toString()) ?? 0.0
          : 0.0,
    );
  }
}
