class WorkerStats {
  final int doneCount;
  final int activeCount;
  final double earningToday;
  final int notificationCount;

  WorkerStats({
    required this.doneCount,
    required this.activeCount,
    required this.earningToday,
    this.notificationCount = 0,
  });

  factory WorkerStats.fromJson(Map<String, dynamic> json) {
    return WorkerStats(
      doneCount: json['done_count'] ?? 0,
      activeCount: json['active_count'] ?? 0,
      earningToday: (json['earning_today'] ?? 0).toDouble(),
      notificationCount: json['notification_count'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'done_count': doneCount,
      'active_count': activeCount,
      'earning_today': earningToday,
      'notification_count': notificationCount,
    };
  }
}
