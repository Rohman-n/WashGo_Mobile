import 'package:flutter/material.dart';
import '../models/order.dart';
import '../models/review.dart';
import '../services/order_service.dart';

class OrderHistoryProvider extends ChangeNotifier {
  List<Order> _activeOrders = [];
  List<Order> _completedOrders = [];
  List<Order> _cancelledOrders = [];
  
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _errorMessage;
  
  int _activePageActive = 1;
  int _activePageCompleted = 1;
  int _activePageCancelled = 1;
  
  bool _hasMoreActive = true;
  bool _hasMoreCompleted = true;
  bool _hasMoreCancelled = true;
  
  Order? _selectedOrder;
  Review? _selectedReview;
  bool _isSubmittingReview = false;

  // Getters
  List<Order> get activeOrders => _activeOrders;
  List<Order> get completedOrders => _completedOrders;
  List<Order> get cancelledOrders => _cancelledOrders;
  
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  String? get errorMessage => _errorMessage;
  
  int get activePageActive => _activePageActive;
  int get activePageCompleted => _activePageCompleted;
  int get activePageCancelled => _activePageCancelled;
  
  bool get hasMoreActive => _hasMoreActive;
  bool get hasMoreCompleted => _hasMoreCompleted;
  bool get hasMoreCancelled => _hasMoreCancelled;
  
  Order? get selectedOrder => _selectedOrder;
  Review? get selectedReview => _selectedReview;
  bool get isSubmittingReview => _isSubmittingReview;

  // ==== FETCH ORDERS ====

  /// Ambil pesanan aktif (halaman pertama)
  Future<void> fetchActiveOrders() async {
    _isLoading = true;
    _activePageActive = 1;
    _hasMoreActive = true;
    notifyListeners();

    final result = await OrderService.getOrderHistory(
      status: 'active',
      page: 1,
    );

    if (result.success) {
      _activeOrders = result.orders;
      _errorMessage = null;
    } else {
      _errorMessage = result.message;
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Load lebih banyak pesanan aktif (pagination)
  Future<void> loadMoreActiveOrders() async {
    if (_isLoadingMore || !_hasMoreActive) return;

    _isLoadingMore = true;
    notifyListeners();

    final result = await OrderService.getOrderHistory(
      status: 'active',
      page: _activePageActive + 1,
    );

    if (result.success) {
      if (result.orders.isEmpty) {
        _hasMoreActive = false;
      } else {
        _activePageActive++;
        _activeOrders.addAll(result.orders);
      }
      _errorMessage = null;
    } else {
      _errorMessage = result.message;
    }

    _isLoadingMore = false;
    notifyListeners();
  }

  /// Ambil pesanan selesai (halaman pertama)
  Future<void> fetchCompletedOrders() async {
    _isLoading = true;
    _activePageCompleted = 1;
    _hasMoreCompleted = true;
    notifyListeners();

    final result = await OrderService.getOrderHistory(
      status: 'completed',
      page: 1,
    );

    if (result.success) {
      _completedOrders = result.orders;
      _errorMessage = null;
    } else {
      _errorMessage = result.message;
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Load lebih banyak pesanan selesai (pagination)
  Future<void> loadMoreCompletedOrders() async {
    if (_isLoadingMore || !_hasMoreCompleted) return;

    _isLoadingMore = true;
    notifyListeners();

    final result = await OrderService.getOrderHistory(
      status: 'completed',
      page: _activePageCompleted + 1,
    );

    if (result.success) {
      if (result.orders.isEmpty) {
        _hasMoreCompleted = false;
      } else {
        _activePageCompleted++;
        _completedOrders.addAll(result.orders);
      }
      _errorMessage = null;
    } else {
      _errorMessage = result.message;
    }

    _isLoadingMore = false;
    notifyListeners();
  }

  /// Ambil pesanan dibatalkan (halaman pertama)
  Future<void> fetchCancelledOrders() async {
    _isLoading = true;
    _activePageCancelled = 1;
    _hasMoreCancelled = true;
    notifyListeners();

    final result = await OrderService.getOrderHistory(
      status: 'cancelled',
      page: 1,
    );

    if (result.success) {
      _cancelledOrders = result.orders;
      _errorMessage = null;
    } else {
      _errorMessage = result.message;
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Load lebih banyak pesanan dibatalkan (pagination)
  Future<void> loadMoreCancelledOrders() async {
    if (_isLoadingMore || !_hasMoreCancelled) return;

    _isLoadingMore = true;
    notifyListeners();

    final result = await OrderService.getOrderHistory(
      status: 'cancelled',
      page: _activePageCancelled + 1,
    );

    if (result.success) {
      if (result.orders.isEmpty) {
        _hasMoreCancelled = false;
      } else {
        _activePageCancelled++;
        _cancelledOrders.addAll(result.orders);
      }
      _errorMessage = null;
    } else {
      _errorMessage = result.message;
    }

    _isLoadingMore = false;
    notifyListeners();
  }

  // ==== ORDER DETAIL ====

  /// Ambil detail pesanan
  Future<void> fetchOrderDetail(int orderId) async {
    _isLoading = true;
    notifyListeners();

    final result = await OrderService.getOrderDetail(orderId);

    if (result.success && result.order != null) {
      _selectedOrder = result.order;
      _errorMessage = null;
    } else {
      _errorMessage = result.message;
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Clear selected order
  void clearSelectedOrder() {
    _selectedOrder = null;
    _selectedReview = null;
    notifyListeners();
  }

  // ==== REORDER ====

  /// Pesan ulang
  Future<Order?> reorderOrder(int orderId) async {
    _isLoading = true;
    notifyListeners();

    final result = await OrderService.reorderOrder(orderId);

    if (result.success && result.order != null) {
      _errorMessage = null;
      _isLoading = false;
      notifyListeners();
      return result.order;
    } else {
      _errorMessage = result.message;
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  // ==== REVIEW ====

  /// Ambil ulasan pesanan
  Future<void> fetchOrderReview(int orderId) async {
    final result = await OrderService.getOrderReview(orderId);

    if (result.success && result.review != null) {
      _selectedReview = result.review;
    } else {
      _selectedReview = null;
    }

    notifyListeners();
  }

  /// Kirim ulasan
  Future<bool> submitReview({
    required int orderId,
    required int rating,
    required String? comment,
    required List<String> tags,
  }) async {
    _isSubmittingReview = true;
    notifyListeners();

    final result = await OrderService.submitReview(
      orderId: orderId,
      rating: rating,
      comment: comment,
      tags: tags,
    );

    if (result.success && result.review != null) {
      _selectedReview = result.review;
      
      // Update order di completed list
      final index = _completedOrders.indexWhere((o) => o.id == orderId);
      if (index != -1) {
        _completedOrders[index] = _completedOrders[index].copyWith(hasReview: true);
      }
      
      // Update selected order
      if (_selectedOrder?.id == orderId) {
        _selectedOrder = _selectedOrder?.copyWith(hasReview: true);
      }
      
      _errorMessage = null;
      _isSubmittingReview = false;
      notifyListeners();
      return true;
    } else {
      _errorMessage = result.message;
      _isSubmittingReview = false;
      notifyListeners();
      return false;
    }
  }

  /// Clear review
  void clearReview() {
    _selectedReview = null;
    notifyListeners();
  }

  /// Reset semua data
  void resetAllData() {
    _activeOrders = [];
    _completedOrders = [];
    _cancelledOrders = [];
    _selectedOrder = null;
    _selectedReview = null;
    _activePageActive = 1;
    _activePageCompleted = 1;
    _activePageCancelled = 1;
    _hasMoreActive = true;
    _hasMoreCompleted = true;
    _hasMoreCancelled = true;
    notifyListeners();
  }
}

// Extension untuk copyWith
extension OrderCopyWith on Order {
  Order copyWith({
    int? id,
    String? customerName,
    String? phoneNumber,
    String? customerLocation,
    String? estimatedDistance,
    double? estimatedDuration,
    ServicePackage? servicePackage,
    double? price,
    String? orderTime,
    String? notes,
    OrderStatus? status,
    String? workerId,
    String? workerName,
    String? workerAvatar,
    double? latitude,
    double? longitude,
    List<String>? documentationPhotos,
    bool? hasReview,
    DateTime? completedAt,
  }) {
    return Order(
      id: id ?? this.id,
      customerName: customerName ?? this.customerName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      customerLocation: customerLocation ?? this.customerLocation,
      estimatedDistance: estimatedDistance ?? this.estimatedDistance,
      estimatedDuration: estimatedDuration ?? this.estimatedDuration,
      servicePackage: servicePackage ?? this.servicePackage,
      price: price ?? this.price,
      orderTime: orderTime ?? this.orderTime,
      notes: notes ?? this.notes,
      status: status ?? this.status,
      workerId: workerId ?? this.workerId,
      workerName: workerName ?? this.workerName,
      workerAvatar: workerAvatar ?? this.workerAvatar,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      documentationPhotos: documentationPhotos ?? this.documentationPhotos,
      hasReview: hasReview ?? this.hasReview,
      completedAt: completedAt ?? this.completedAt,
    );
  }
}
