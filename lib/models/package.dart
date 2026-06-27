class Package {
  final int id;
  final String name;
  final String description;
  final double price;
  final int durationMinutes;
  final List<String> vehicleTypes; // ['mobil', 'motor', 'truck']
  final List<String> items; // Work items/checklist
  final bool isPopular;
  final String? imageUrl;

  Package({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.durationMinutes,
    required this.vehicleTypes,
    required this.items,
    this.isPopular = false,
    this.imageUrl,
  });

  /// Create Package from JSON (from API)
  factory Package.fromJson(Map<String, dynamic> json) {
    return Package(
      id: json['id'] as int? ?? 0,
      name: (json['name'] ?? json['nama'] ?? '') as String,
      description: (json['description'] ?? json['deskripsi'] ?? '') as String,
      price: double.tryParse((json['price'] ?? json['harga'] ?? 0).toString()) ?? 0.0,
      durationMinutes: int.tryParse((json['duration_minutes'] ?? json['durasi_menit'] ?? 0).toString()) ?? 0,
      vehicleTypes: List<String>.from(json['vehicle_types'] ?? (json['tipe_kendaraan'] != null ? [json['tipe_kendaraan']] : [])),
      items: List<String>.from(json['items'] as List? ?? []),
      isPopular: json['is_popular'] as bool? ?? false,
      imageUrl: json['image_url'] as String?,
    );
  }

  /// Convert Package to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'duration_minutes': durationMinutes,
      'vehicle_types': vehicleTypes,
      'items': items,
      'is_popular': isPopular,
      'image_url': imageUrl,
    };
  }

  /// Check if package supports a specific vehicle type
  bool supportsVehicleType(String vehicleType) {
    return vehicleTypes.contains(vehicleType);
  }

  /// Get formatted duration string
  String get formattedDuration {
    if (durationMinutes < 60) {
      return '$durationMinutes menit';
    } else {
      final hours = durationMinutes ~/ 60;
      final minutes = durationMinutes % 60;
      if (minutes == 0) {
        return '$hours jam';
      } else {
        return '$hours jam $minutes menit';
      }
    }
  }

  @override
  String toString() => 'Package(id: $id, name: $name, price: $price)';
}

/// API Response wrapper for packages list
class PackagesResponse {
  final bool success;
  final List<Package> packages;
  final String message;

  PackagesResponse({
    required this.success,
    required this.packages,
    required this.message,
  });

  factory PackagesResponse.fromJson(Map<String, dynamic> json) {
    return PackagesResponse(
      success: json['success'] as bool? ?? false,
      packages: (json['data'] as List?)
          ?.map((p) => Package.fromJson(p as Map<String, dynamic>))
          .toList() ?? [],
      message: json['message'] as String? ?? '',
    );
  }
}
