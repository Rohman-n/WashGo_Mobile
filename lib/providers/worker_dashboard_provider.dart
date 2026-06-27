import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import '../models/worker_stats.dart';
import '../models/order.dart';
import '../models/incoming_order_notification.dart';
import '../services/worker_service.dart';
import '../services/auth_service.dart';

class WorkerDashboardProvider extends ChangeNotifier {
  // Services
  final WorkerService _workerService = WorkerService();

  // State
  WorkerStats? _stats;
  List<Order> _todayOrders = [];
  IncomingOrderNotification? _incomingOrder;
  bool _isLoading = false;
  bool _isAvailable = true;
  String? _errorMessage;
  int _notificationCount = 0;

  // Firebase references
  DatabaseReference? _incomingOrderRef;
  StreamSubscription? _incomingOrderSubscription;

  // Getters
  WorkerStats? get stats => _stats;
  List<Order> get todayOrders => _todayOrders;
  IncomingOrderNotification? get incomingOrder => _incomingOrder;
  bool get isLoading => _isLoading;
  bool get isAvailable => _isAvailable;
  String? get errorMessage => _errorMessage;
  int get notificationCount => _notificationCount;

  WorkerDashboardProvider() {
    _initializeFirebase();
  }

  // ===== INITIALIZATION & FIREBASE =====

  void _initializeFirebase() {
    _setupIncomingOrderListener();
  }

  /// Setup listener untuk incoming orders dari Firebase
  void _setupIncomingOrderListener() async {
    try {
      final userId = await _getUserId();
      if (userId == null) return;

      _incomingOrderRef =
          FirebaseDatabase.instance.ref('workers/$userId/incoming_order');

      _incomingOrderSubscription = _incomingOrderRef!.onValue.listen(
        (event) {
          if (event.snapshot.exists) {
            try {
              final data = Map<String, dynamic>.from(
                event.snapshot.value as Map,
              );
              _incomingOrder = IncomingOrderNotification.fromJson(data);
              _notificationCount++;
              notifyListeners();
            } catch (e) {
              print('Error parsing incoming order: $e');
            }
          } else {
            _incomingOrder = null;
            notifyListeners();
          }
        },
        onError: (error) {
          print('Firebase listener error: $error');
        },
      );
    } catch (e) {
      print('Error setting up Firebase listener: $e');
    }
  }

  /// Dapatkan user ID dari secure storage
  Future<String?> _getUserId() async {
    try {
      final user = await AuthService.getUserData();
      return user?.id.toString();
    } catch (e) {
      print('Error getting user ID: $e');
      return null;
    }
  }

  // ===== DATA FETCHING =====

  /// Load semua data dashboard
  Future<void> loadDashboard() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await Future.wait([
        _fetchStats(),
        _fetchTodayOrders(),
      ]);
    } catch (e) {
      _errorMessage = 'Gagal memuat dashboard: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Fetch statistik hari ini
  Future<void> _fetchStats() async {
    try {
      final stats = await _workerService.getTodayStats();
      _stats = WorkerStats(
        doneCount: stats.doneCount,
        activeCount: stats.activeCount,
        earningToday: stats.todayEarnings,
        notificationCount: _notificationCount, // Keep existing notification count
      );
        } catch (e) {
      print('Error fetching stats: $e');
    }
  }

  /// Fetch pesanan hari ini
  Future<void> _fetchTodayOrders() async {
    try {
      final orders = await _workerService.getTodayOrders();
      _todayOrders = orders.map((o) => Order.fromJson(o)).toList();
    } catch (e) {
      print('Error fetching today orders: $e');
    }
  }

  // ===== AVAILABILITY TOGGLE =====

  /// Toggle ketersediaan karyawan
  Future<bool> toggleAvailability(bool newStatus) async {
    try {
      final success = await _workerService.updateAvailability(newStatus);
      if (success) {
        _isAvailable = newStatus;
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      _errorMessage = 'Gagal mengubah status: $e';
      notifyListeners();
      return false;
    }
  }

  // ===== ORDER ACTIONS =====

  /// Terima incoming order
  Future<bool> acceptIncomingOrder() async {
    if (_incomingOrder == null) return false;

    try {
      await _workerService.acceptOrder(_incomingOrder!.orderId.toString());
      // Jika berhasil (tidak throw exception)
      await _clearIncomingOrder();
      // Refresh orders
      await _fetchTodayOrders();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal menerima pesanan: $e';
      notifyListeners();
      return false;
    }
  }

  /// Tolak incoming order
  Future<bool> rejectIncomingOrder() async {
    if (_incomingOrder == null) return false;

    try {
      await _workerService.rejectOrder(_incomingOrder!.orderId.toString());
      // Jika berhasil (tidak throw exception)
      await _clearIncomingOrder();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal menolak pesanan: $e';
      notifyListeners();
      return false;
    }
  }

  /// Clear incoming order dari Firebase
  Future<void> _clearIncomingOrder() async {
    try {
      final userId = await _getUserId();
      if (userId != null) {
        await FirebaseDatabase.instance
            .ref('workers/$userId/incoming_order')
            .remove();
      }
    } catch (e) {
      print('Error clearing incoming order: $e');
    }
  }

  /// Refresh data
  Future<void> refresh() async {
    await loadDashboard();
  }

  @override
  void dispose() {
    _incomingOrderSubscription?.cancel();
    super.dispose();
  }
}
