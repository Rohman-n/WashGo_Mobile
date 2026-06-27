
class Banner {
  final int id;
  final String title;
  final String description;
  final String imageUrl;
  final String? actionUrl;
  final bool isActive;
  final DateTime createdAt;

  Banner({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    this.actionUrl,
    this.isActive = true,
    required this.createdAt,
  });

  factory Banner.fromJson(Map<String, dynamic> json) {
    return Banner(
      id: json['id'] as int? ?? 0,
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      imageUrl: json['image_url'] as String? ?? '',
      actionUrl: json['action_url'] as String?,
      isActive: json['is_active'] as bool? ?? true,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'image_url': imageUrl,
      'action_url': actionUrl,
      'is_active': isActive,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

class BannersResponse {
  final bool success;
  final List<Banner> banners;
  final String message;

  BannersResponse({
    required this.success,
    required this.banners,
    required this.message,
  });

  factory BannersResponse.fromJson(Map<String, dynamic> json) {
    final banners = (json['data'] as List?)
            ?.map((b) => Banner.fromJson(b as Map<String, dynamic>))
            .toList() ??
        [];

    return BannersResponse(
      success: json['success'] as bool? ?? false,
      banners: banners,
      message: json['message'] as String? ?? '',
    );
  }
}
