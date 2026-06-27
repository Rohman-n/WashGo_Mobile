class IncomingOrderNotification {
  final int orderId;
  final String customerName;
  final String servicePackage;
  final String estimatedDistance;
  final double estimatedDuration; // dalam menit
  final DateTime orderTime;
  final String customerLocation;
  final String phoneNumber;
  final double price;
  final String? notes;
  final double? latitude;
  final double? longitude;

  IncomingOrderNotification({
    required this.orderId,
    required this.customerName,
    required this.servicePackage,
    required this.estimatedDistance,
    required this.estimatedDuration,
    required this.orderTime,
    required this.customerLocation,
    required this.phoneNumber,
    required this.price,
    this.notes,
    this.latitude,
    this.longitude,
  });

  factory IncomingOrderNotification.fromJson(Map<String, dynamic> json) {
    return IncomingOrderNotification(
      orderId: json['id'] ?? json['order_id'] ?? 0,
      customerName: json['customer_name'] ?? '',
      servicePackage: json['service_package'] ?? 'Standar',
      estimatedDistance: json['estimated_distance'] ?? '0 km',
      estimatedDuration: (json['estimated_duration'] ?? 0).toDouble(),
      orderTime: json['order_time'] != null
          ? DateTime.parse(json['order_time'])
          : DateTime.now(),
      customerLocation: json['customer_location'] ?? '',
      phoneNumber: json['phone_number'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      notes: json['notes'],
      latitude: json['latitude']?.toDouble(),
      longitude: json['longitude']?.toDouble(),
    );
  }

  String get formattedPrice {
    final formatter = NumberFormatHelper();
    return 'Rp${formatter.formatCurrency(price)}';
  }

  String get formattedTime {
    final hour = orderTime.hour.toString().padLeft(2, '0');
    final minute = orderTime.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}

class NumberFormatHelper {
  String formatCurrency(double value) {
    final parts = value.toStringAsFixed(0).split('');
    String result = '';
    int count = 0;
    for (int i = parts.length - 1; i >= 0; i--) {
      if (count > 0 && count % 3 == 0) {
        result = '.$result';
      }
      result = parts[i] + result;
      count++;
    }
    return result;
  }
}
