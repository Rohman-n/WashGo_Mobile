import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'dart:async';
import '../models/order.dart';
import '../services/order_service.dart';

class WorkerLocation {
  final double latitude;
  final double longitude;
  final String workerId;
  final String? workerName;
  final String? workerAvatar;
  final double? rating;

  WorkerLocation({
    required this.latitude,
    required this.longitude,
    required this.workerId,
    this.workerName,
    this.workerAvatar,
    this.rating,
  });

  factory WorkerLocation.fromJson(Map<String, dynamic> json) {
    return WorkerLocation(
      latitude: (json['latitude'] ?? 0).toDouble(),
      longitude: (json['longitude'] ?? 0).toDouble(),
      workerId: json['worker_id'] ?? '',
      workerName: json['worker_name'],
      workerAvatar: json['worker_avatar'],
      rating: json['rating']?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
    'latitude': latitude,
    'longitude': longitude,
    'worker_id': workerId,
    'worker_name': workerName,
    'worker_avatar': workerAvatar,
    'rating': rating,
  };
}

class OrderTrackingProvider with ChangeNotifier {
  Order? _currentOrder;
  WorkerLocation? _workerLocation;
  bool _isLoading = false;
  String _errorMessage = '';
  Timer? _pollingTimer;
  StreamSubscription? _firebaseSubscription;
  StreamSubscription? _workerLocationSubscription;
  
  // Timestamps for status updates
  Map<String, DateTime> _statusTimestamps = {};

  Order? get currentOrder => _currentOrder;
  WorkerLocation? get workerLocation => _workerLocation;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;
  Map<String, DateTime> get statusTimestamps => _statusTimestamps;

  /// Initialize tracking with Firebase realtime database
  Future<void> initializeTracking(
    int orderId, {
    bool useFirebase = true,
    int pollingIntervalSeconds = 10,
  }) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      // Fetch initial order data
      final result = await OrderService.getOrderDetail(orderId);
      
      if (result.success && result.order != null) {
        _currentOrder = result.order!;
        _initializeStatusTimestamps();
        notifyListeners();

        if (useFirebase) {
          _setupFirebaseListeners(orderId);
        } else {
          _setupPolling(orderId, pollingIntervalSeconds);
        }
      } else {
        _errorMessage = result.message;
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = 'Error: $e';
      notifyListeners();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Setup Firebase realtime listeners
  void _setupFirebaseListeners(int orderId) {
    final database = FirebaseDatabase.instance;
    
    // Listen to order status changes
    _firebaseSubscription = database
        .ref('orders/$orderId/status')
        .onValue
        .listen((DatabaseEvent event) {
      if (event.snapshot.exists) {
        final status = event.snapshot.value.toString();
        _updateOrderStatus(status, DateTime.now());
      }
    });

    // Listen to worker location updates
    if (_currentOrder?.workerId != null) {
      _setupWorkerLocationListener(_currentOrder!.workerId!);
    }
  }

  /// Setup worker location listener from Firebase
  void _setupWorkerLocationListener(String workerId) {
    final database = FirebaseDatabase.instance;
    
    _workerLocationSubscription = database
        .ref('workers/$workerId/location')
        .onValue
        .listen((DatabaseEvent event) {
      if (event.snapshot.exists) {
        final data = Map<String, dynamic>.from(
          event.snapshot.value as Map<dynamic, dynamic>,
        );
        _workerLocation = WorkerLocation(
          latitude: (data['lat'] ?? 0).toDouble(),
          longitude: (data['lng'] ?? 0).toDouble(),
          workerId: workerId,
          workerName: _currentOrder?.workerName,
          workerAvatar: _currentOrder?.workerAvatar,
          rating: (data['rating'] ?? 0).toDouble(),
        );
        notifyListeners();
      }
    });
  }

  /// Setup polling for order updates (alternative to Firebase)
  void _setupPolling(int orderId, int intervalSeconds) {
    _pollingTimer = Timer.periodic(
      Duration(seconds: intervalSeconds),
      (_) async {
        final result = await OrderService.getOrderDetail(orderId);
        if (result.success && result.order != null) {
          final previousOrder = _currentOrder;
          _currentOrder = result.order!;
          
          // Detect status change
          if (previousOrder?.status != _currentOrder!.status) {
            _updateOrderStatus(
              _currentOrder!.status.toString(),
              DateTime.now(),
            );
          }
          
          notifyListeners();
        }
      },
    );
  }

  /// Update order status and timestamp
  void _updateOrderStatus(String status, DateTime timestamp) {
    _statusTimestamps[status] = timestamp;
    notifyListeners();
  }

  /// Initialize status timestamps from current order
  void _initializeStatusTimestamps() {
    if (_currentOrder != null) {
      _statusTimestamps = {
        'confirmed': DateTime.now(),
      };
    }
  }

  /// Calculate time estimate based on current distance
  String getTimeEstimate() {
    if (_currentOrder == null || _workerLocation == null) {
      return _currentOrder?.estimatedDuration.toStringAsFixed(0) ?? '0';
    }

    // Simple estimation: assume average speed of 40 km/h
    final estimatedDistance = _currentOrder!.estimatedDistance;
    final distance = _parseDistance(estimatedDistance);
    
    if (distance == null) return _currentOrder!.estimatedDuration.toStringAsFixed(0);
    
    const avgSpeedKmh = 40.0;
    final estimatedMinutes = ((distance / avgSpeedKmh) * 60).toInt();
    
    return estimatedMinutes.toString();
  }

  /// Cancel order
  Future<bool> cancelOrder(int orderId) async {
    try {
      _isLoading = true;
      notifyListeners();
      
      final result = await OrderService.cancelOrder(orderId);
      
      _isLoading = false;
      if (result.success) {
        _currentOrder = _currentOrder?.copyWithStatus(OrderStatus.cancelled);
      } else {
        _errorMessage = result.message;
      }
      notifyListeners();
      
      return result.success;
    } catch (e) {
      _errorMessage = 'Error: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Parse distance string (e.g., "5.2 km" -> 5.2)
  double? _parseDistance(String distanceStr) {
    try {
      return double.parse(distanceStr.replaceAll(' km', '').trim());
    } catch (e) {
      return null;
    }
  }

  /// Get current status as readable string
  String getStatusLabel(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return 'Menunggu Konfirmasi';
      case OrderStatus.accepted:
        return 'Dikonfirmasi';
      case OrderStatus.inProgress:
        return 'Dalam Proses';
      case OrderStatus.completed:
        return 'Selesai';
      case OrderStatus.rejected:
        return 'Ditolak';
      case OrderStatus.cancelled:
        return 'Dibatalkan';
    }
  }

  /// Get status icon
  IconData getStatusIcon(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return Icons.schedule;
      case OrderStatus.accepted:
        return Icons.check_circle;
      case OrderStatus.inProgress:
        return Icons.directions_run;
      case OrderStatus.completed:
        return Icons.check_circle;
      case OrderStatus.rejected:
        return Icons.cancel;
      case OrderStatus.cancelled:
        return Icons.cancel;
    }
  }

  /// Get status color
  Color getStatusColor(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return Colors.grey;
      case OrderStatus.accepted:
        return Colors.blue;
      case OrderStatus.inProgress:
        return Colors.orange;
      case OrderStatus.completed:
        return Colors.green;
      case OrderStatus.rejected:
        return Colors.red;
      case OrderStatus.cancelled:
        return Colors.red;
    }
  }

  bool _disposed = false;

  @override
  void notifyListeners() {
    if (!_disposed) {
      super.notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _pollingTimer?.cancel();
    _firebaseSubscription?.cancel();
    _workerLocationSubscription?.cancel();
    super.dispose();
  }
}

// Extension to Order class for copying with new status
extension OrderCopyWith on Order {
  Order copyWithStatus(OrderStatus newStatus) {
    return Order(
      id: id,
      customerName: customerName,
      phoneNumber: phoneNumber,
      customerLocation: customerLocation,
      estimatedDistance: estimatedDistance,
      estimatedDuration: estimatedDuration,
      servicePackage: servicePackage,
      price: price,
      orderTime: orderTime,
      notes: notes,
      status: newStatus,
      workerId: workerId,
      workerName: workerName,
      workerAvatar: workerAvatar,
      workerRating: workerRating,
      latitude: latitude,
      longitude: longitude,
      documentationPhotos: documentationPhotos,
      hasReview: hasReview,
      completedAt: completedAt,
    );
  }
}
