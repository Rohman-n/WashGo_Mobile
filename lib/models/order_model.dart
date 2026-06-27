class OrderModel {
  final int? id;
  final int? userId;
  final int packageId;
  final String vehicleType;
  final double latitude;
  final double longitude;
  final String address;
  final String? notes;
  final DateTime? scheduledAt;
  final String paymentMethod;
  final double totalAmount;
  final String status;
  final int? workerId;
  final String? workerName;
  final double? workerRating;
  final List<String>? photos;
  final DateTime? createdAt;
  final DateTime? completedAt;

  OrderModel({
    this.id,
    this.userId,
    required this.packageId,
    required this.vehicleType,
    required this.latitude,
    required this.longitude,
    required this.address,
    this.notes,
    this.scheduledAt,
    required this.paymentMethod,
    required this.totalAmount,
    this.status = 'pending',
    this.workerId,
    this.workerName,
    this.workerRating,
    this.photos,
    this.createdAt,
    this.completedAt,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id'],
      userId: json['user_id'],
      packageId: json['package_id'] ?? 0,
      vehicleType: json['vehicle_type'] ?? '',
      latitude: (json['latitude'] ?? 0).toDouble(),
      longitude: (json['longitude'] ?? 0).toDouble(),
      address: json['address'] ?? '',
      notes: json['notes'],
      scheduledAt: json['scheduled_at'] != null 
          ? DateTime.parse(json['scheduled_at']) 
          : null,
      paymentMethod: json['payment_method'] ?? '',
      totalAmount: (json['total_amount'] ?? 0).toDouble(),
      status: json['status'] ?? 'pending',
      workerId: json['worker_id'],
      workerName: json['worker_name'],
      workerRating: json['worker_rating']?.toDouble(),
      photos: json['photos'] != null ? List<String>.from(json['photos']) : null,
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at']) 
          : null,
      completedAt: json['completed_at'] != null 
          ? DateTime.parse(json['completed_at']) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'package_id': packageId,
      'vehicle_type': vehicleType,
      'latitude': latitude,
      'longitude': longitude,
      'address': address,
      'notes': notes,
      'scheduled_at': scheduledAt?.toIso8601String(),
      'payment_method': paymentMethod,
      'total_amount': totalAmount,
      'status': status,
      'worker_id': workerId,
      'worker_name': workerName,
      'worker_rating': workerRating,
      'photos': photos,
      'created_at': createdAt?.toIso8601String(),
      'completed_at': completedAt?.toIso8601String(),
    };
  }
}
