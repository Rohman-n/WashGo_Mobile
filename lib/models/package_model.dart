class PackageModel {
  final int id;
  final String name;
  final String description;
  final double price;
  final int durationMinutes;
  final List<String> vehicleTypes;
  final List<String> items;
  final bool isPopular;
  final String? imageUrl;

  PackageModel({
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

  factory PackageModel.fromJson(Map<String, dynamic> json) {
    return PackageModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      durationMinutes: json['duration_minutes'] ?? 0,
      vehicleTypes: List<String>.from(json['vehicle_types'] ?? []),
      items: List<String>.from(json['items'] ?? []),
      isPopular: json['is_popular'] ?? false,
      imageUrl: json['image_url'],
    );
  }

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
}
