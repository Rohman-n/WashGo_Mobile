class Review {
  final int id;
  final int orderId;
  final int workerId;
  final String workerName;
  final String workerAvatar;
  final int rating;
  final String? comment;
  final List<String> tags;
  final DateTime createdAt;

  Review({
    required this.id,
    required this.orderId,
    required this.workerId,
    required this.workerName,
    required this.workerAvatar,
    required this.rating,
    this.comment,
    required this.tags,
    required this.createdAt,
  });

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id: json['id'] ?? 0,
      orderId: json['order_id'] ?? 0,
      workerId: json['worker_id'] ?? 0,
      workerName: json['worker_name'] ?? '',
      workerAvatar: json['worker_avatar'] ?? '',
      rating: json['rating'] ?? 0,
      comment: json['comment'],
      tags: List<String>.from(json['tags'] ?? []),
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'order_id': orderId,
      'worker_id': workerId,
      'worker_name': workerName,
      'worker_avatar': workerAvatar,
      'rating': rating,
      'comment': comment,
      'tags': tags,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
