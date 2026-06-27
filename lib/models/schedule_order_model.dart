enum VehicleType {
  mobil,
  motor,
  truk,
}

enum PaymentMethod {
  bank,
  gopay,
  ovo,
  qris,
}

class TimeSlot {
  final String id;
  final String time; // Format: "08:00" - "09:00"
  final bool available;

  TimeSlot({
    required this.id,
    required this.time,
    required this.available,
  });

  factory TimeSlot.fromJson(Map<String, dynamic> json) {
    return TimeSlot(
      id: json['id'] ?? '',
      time: json['time'] ?? '',
      available: json['available'] ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'time': time,
    'available': available,
  };
}

class ServicePackageDetail {
  final int id;
  final String name;
  final String description;
  final double price;
  final List<String> features;

  ServicePackageDetail({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.features,
  });

  factory ServicePackageDetail.fromJson(Map<String, dynamic> json) {
    return ServicePackageDetail(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      features: List<String>.from(json['features'] ?? []),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'price': price,
    'features': features,
  };
}

class OrderRequest {
  final int packageId;
  final String vehicleType; // mobil, motor, truk
  final double latitude;
  final double longitude;
  final String address;
  final String? notes;
  final DateTime? scheduledAt;
  final String paymentMethod; // bank, gopay, ovo, qris
  final bool isScheduled;

  OrderRequest({
    required this.packageId,
    required this.vehicleType,
    required this.latitude,
    required this.longitude,
    required this.address,
    this.notes,
    this.scheduledAt,
    required this.paymentMethod,
    required this.isScheduled,
  });

  Map<String, dynamic> toJson() => {
    'paket_id': packageId, // Changed from package_id
    'vehicle_type': vehicleType,
    'latitude': latitude,
    'longitude': longitude,
    'alamat': address, // Changed from address
    'catatan': notes, // Changed from notes
    'scheduled_at': isScheduled ? scheduledAt?.toIso8601String() : null,
    'payment_method': paymentMethod,
    'is_scheduled': isScheduled,
  };
}

class OrderResponse {
  final int orderId;
  final String status;
  final String? paymentUrl;
  final String? paymentInstruction;
  final DateTime createdAt;

  OrderResponse({
    required this.orderId,
    required this.status,
    this.paymentUrl,
    this.paymentInstruction,
    required this.createdAt,
  });

  factory OrderResponse.fromJson(Map<String, dynamic> json) {
    return OrderResponse(
      orderId: json['id'] ?? json['order_id'] ?? 0,
      status: json['status'] ?? '',
      paymentUrl: json['payment_url'],
      paymentInstruction: json['payment_instruction'],
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at']) 
          : DateTime.now(),
    );
  }
}
