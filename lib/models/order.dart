enum OrderStatus {
  pending,
  accepted,
  inProgress,
  completed,
  rejected,
  cancelled,
}

enum ServicePackage {
  basic,
  standard,
  premium,
}

class Order {
  final int id;
  final String? orderCode;
  final String customerName;
  final String phoneNumber;
  final String customerLocation;
  final String estimatedDistance;
  final double estimatedDuration; // dalam jam
  final ServicePackage servicePackage;
  final String? packageName;
  final double price;
  final String orderTime; // ISO format
  final String? notes;
  final OrderStatus status;
  final String? statusLabel;
  final String? workerId;
  final String? workerName;
  final String? workerAvatar;
  final double? workerRating;
  final double? latitude;
  final double? longitude;
  final List<String> documentationPhotos;
  final bool hasReview;
  final DateTime? completedAt;

  Order({
    required this.id,
    this.orderCode,
    required this.customerName,
    required this.phoneNumber,
    required this.customerLocation,
    required this.estimatedDistance,
    required this.estimatedDuration,
    required this.servicePackage,
    this.packageName,
    required this.price,
    required this.orderTime,
    this.notes,
    required this.status,
    this.statusLabel,
    this.workerId,
    this.workerName,
    this.workerAvatar,
    this.workerRating,
    this.latitude,
    this.longitude,
    this.documentationPhotos = const [],
    this.hasReview = false,
    this.completedAt,
  });

  double get earnings => price;
  double get customerRating => 5.0; // Placeholder

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'],
      orderCode: json['order_code'],
      customerName: json['customer_name'] ?? '',
      phoneNumber: json['phone_number'] ?? '',
      customerLocation: json['customer_location'] ?? json['alamat'] ?? '',
      estimatedDistance: json['estimated_distance'] ?? '0 km',
      estimatedDuration: double.tryParse((json['estimated_duration'] ?? 0).toString()) ?? 0.0,
      servicePackage: _parsePackage(json['service_package'] ?? (json['paket'] != null ? json['paket']['nama'] : null)),
      packageName: json['paket'] != null ? json['paket']['nama'] : json['service_package'],
      price: double.tryParse((json['price'] ?? json['total_harga'] ?? 0).toString()) ?? 0.0,
      orderTime: json['order_time'] ?? json['created_at'] ?? DateTime.now().toIso8601String(),
      notes: json['notes'] ?? json['catatan'],
      status: _parseStatus(json['status']),
      statusLabel: json['label_status'] ?? json['status'],
      workerId: json['worker_id']?.toString(),
      workerName: json['worker_name'] ?? (json['karyawan'] != null ? json['karyawan']['name'] : null),
      workerAvatar: json['worker_avatar'],
      workerRating: double.tryParse((json['worker_rating'] ?? 0).toString()),
      latitude: double.tryParse((json['latitude'] ?? 0).toString()),
      longitude: double.tryParse((json['longitude'] ?? 0).toString()),
      documentationPhotos: List<String>.from(json['documentation_photos'] ?? []),
      hasReview: json['has_review'] ?? false,
      completedAt: json['completed_at'] != null ? DateTime.tryParse(json['completed_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customer_name': customerName,
      'phone_number': phoneNumber,
      'customer_location': customerLocation,
      'estimated_distance': estimatedDistance,
      'estimated_duration': estimatedDuration,
      'service_package': _packageToString(servicePackage),
      'price': price,
      'order_time': orderTime,
      'worker_name': workerName,
      'worker_avatar': workerAvatar,
      'worker_rating': workerRating,
      'latitude': latitude,
      'longitude': longitude,
      'documentation_photos': documentationPhotos,
      'has_review': hasReview,
      'completed_at': completedAt?.toIso8601String(),
      'notes': notes,
      'status': _statusToString(status),
      'worker_id': workerId,
    };
  }

  static ServicePackage _parsePackage(String? value) {
    switch (value?.toLowerCase()) {
      case 'basic':
        return ServicePackage.basic;
      case 'standard':
        return ServicePackage.standard;
      case 'premium':
        return ServicePackage.premium;
      default:
        return ServicePackage.standard;
    }
  }

  static String _packageToString(ServicePackage package) {
    return package.name.toLowerCase();
  }

  static OrderStatus _parseStatus(String? value) {
    switch (value?.toLowerCase()) {
      case 'pending':
        return OrderStatus.pending;
      case 'accepted':
        return OrderStatus.accepted;
      case 'in_progress':
      case 'inprogress':
        return OrderStatus.inProgress;
      case 'completed':
        return OrderStatus.completed;
      case 'rejected':
        return OrderStatus.rejected;
      case 'cancelled':
        return OrderStatus.cancelled;
      default:
        return OrderStatus.pending;
    }
  }

  static String _statusToString(OrderStatus status) {
    return status.name.replaceAll(RegExp(r'(?<=[a-z])(?=[A-Z])'), '_').toLowerCase();
  }

  String getPackageLabel() {
    switch (servicePackage) {
      case ServicePackage.basic:
        return 'Paket Dasar';
      case ServicePackage.standard:
        return 'Paket Standar';
      case ServicePackage.premium:
        return 'Paket Premium';
    }
  }

  String getStatusLabel() {
    switch (status) {
      case OrderStatus.pending:
        return 'Menunggu';
      case OrderStatus.accepted:
        return 'Diterima';
      case OrderStatus.inProgress:
        return 'Dalam Perjalanan';
      case OrderStatus.completed:
        return 'Selesai';
      case OrderStatus.rejected:
        return 'Ditolak';
      case OrderStatus.cancelled:
        return 'Dibatalkan';
    }
  }
}
