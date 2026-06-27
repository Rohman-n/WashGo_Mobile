import 'package:flutter/material.dart';
import '../models/order.dart';
import '../services/worker_service.dart';

class WorkerHistoryProvider extends ChangeNotifier {
  final WorkerService _workerService = WorkerService();

  bool _isLoading = false;
  String? _errorMessage;
  List<Order> _allOrders = [];
  double _totalEarnings = 0;
  int _totalOrders = 0;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<Order> get allOrders => _allOrders;
  double get totalEarnings => _totalEarnings;
  int get totalOrders => _totalOrders;

  Future<void> loadHistory() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final ordersData = await _workerService.getOrders();
      _allOrders = ordersData.map((o) => Order.fromJson(o)).toList();
      
      // Sort orders by time descending
      _allOrders.sort((a, b) => DateTime.parse(b.orderTime).compareTo(DateTime.parse(a.orderTime)));

      final stats = await _workerService.getStatsByPeriod('monthly');
      if (stats.isNotEmpty) {
        _totalEarnings = double.tryParse(stats['total_earnings']?.toString() ?? '0') ?? 0;
        _totalOrders = int.tryParse(stats['total_orders']?.toString() ?? '0') ?? _allOrders.length;
      } else {
        // Fallback to calculate locally if stats endpoint doesn't return data
        _totalOrders = _allOrders.where((o) => o.status == OrderStatus.completed).length;
        _totalEarnings = _allOrders
            .where((o) => o.status == OrderStatus.completed)
            .fold(0.0, (sum, item) => sum + item.price);
      }
    } catch (e) {
      _errorMessage = 'Gagal memuat riwayat: $e';
      print(_errorMessage);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
