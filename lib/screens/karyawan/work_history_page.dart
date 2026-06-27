import 'package:flutter/material.dart';
import '../../models/order.dart';
import '../../utils/app_constants.dart';
import 'widgets/work_history_summary_widget.dart';
import 'widgets/work_history_card_widget.dart';

enum WorkHistoryPeriod { daily, weekly, monthly }

class WorkHistoryPage extends StatefulWidget {
  final List<Order>? completedOrders;

  const WorkHistoryPage({
    super.key,
    this.completedOrders,
  });

  @override
  State<WorkHistoryPage> createState() => _WorkHistoryPageState();
}

class _WorkHistoryPageState extends State<WorkHistoryPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  WorkHistoryPeriod _selectedPeriod = WorkHistoryPeriod.daily;

  // Sample data - replace with actual data from provider/API
  final List<Order> _sampleOrders = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadSampleData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _loadSampleData() {
    // TODO: Load real data from WorkerService based on period
    // For now, use sample data or provided orders
    // In production: fetch from API based on _selectedPeriod
  }

  List<Order> _getFilteredOrders() {
    final orders = widget.completedOrders ?? _sampleOrders;
    final now = DateTime.now();
    final List<Order> filtered = [];

    for (final order in orders) {
      if (order.status != OrderStatus.completed &&
          order.status != OrderStatus.cancelled) {
        continue;
      }

      final orderDate = DateTime.parse(order.orderTime);
      final daysDifference = now.difference(orderDate).inDays;

      switch (_selectedPeriod) {
        case WorkHistoryPeriod.daily:
          if (daysDifference == 0) filtered.add(order);
          break;
        case WorkHistoryPeriod.weekly:
          if (daysDifference <= 7) filtered.add(order);
          break;
        case WorkHistoryPeriod.monthly:
          if (daysDifference <= 30) filtered.add(order);
          break;
      }
    }

    return filtered;
  }

  int _getTotalOrders() {
    return _getFilteredOrders().length;
  }

  double _getTotalEarnings() {
    return _getFilteredOrders()
        .fold(0.0, (sum, order) => sum + (order.earnings ?? 0));
  }

  double _getAverageRating() {
    final orders = _getFilteredOrders();
    if (orders.isEmpty) return 0.0;

    final totalRating = orders.fold(
      0.0,
      (sum, order) => sum + (order.customerRating ?? 0),
    );
    return totalRating / orders.length;
  }

  String _getPeriodLabel() {
    final now = DateTime.now();
    switch (_selectedPeriod) {
      case WorkHistoryPeriod.daily:
        return 'Hari ini, ${now.day} ${_getMonthName(now.month)} ${now.year}';
      case WorkHistoryPeriod.weekly:
        final startDate = now.subtract(Duration(days: now.weekday - 1));
        return 'Minggu ini (${startDate.day} - ${now.day} ${_getMonthName(now.month)})';
      case WorkHistoryPeriod.monthly:
        return '${_getMonthName(now.month)} ${now.year}';
    }
  }

  String _getMonthName(int month) {
    const months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember'
    ];
    return months[month - 1];
  }

  void _handleOrderTap(Order order) {
    // TODO: Navigate to order detail page (read-only)
    // Navigator.push(
    //   context,
    //   MaterialPageRoute(
    //     builder: (context) => OrderDetailPage(order: order),
    //   ),
    // );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Pesanan #${order.id} - ${order.customerName}'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredOrders = _getFilteredOrders();
    final totalOrders = _getTotalOrders();
    final totalEarnings = _getTotalEarnings();
    final averageRating = _getAverageRating();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Pekerjaan'),
        backgroundColor: AppConstants.primaryColor,
        elevation: 0,
      ),
      body: Column(
        children: [
          // ===== TAB BAR FOR PERIOD FILTER =====
          Container(
            color: AppConstants.primaryColor,
            child: TabBar(
              controller: _tabController,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white70,
              indicatorColor: Colors.white,
              indicatorWeight: 3,
              onTap: (index) {
                setState(() {
                  _selectedPeriod = WorkHistoryPeriod.values[index];
                });
              },
              tabs: const [
                Tab(text: 'Harian'),
                Tab(text: 'Mingguan'),
                Tab(text: 'Bulanan'),
              ],
            ),
          ),

          // ===== MAIN CONTENT =====
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(AppConstants.paddingMedium),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ===== SUMMARY SECTION =====
                    WorkHistorySummaryWidget(
                      totalOrders: totalOrders,
                      totalEarnings: totalEarnings,
                      averageRating: averageRating,
                      periodLabel: _getPeriodLabel(),
                    ),
                    const SizedBox(height: 24),

                    // ===== ORDER LIST SECTION =====
                    if (filteredOrders.isEmpty)
                      _buildEmptyState(context)
                    else ...[
                      Text(
                        'Pesanan Selesai (${filteredOrders.length})',
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                      ),
                      const SizedBox(height: 12),
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: filteredOrders.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final order = filteredOrders[index];
                          return WorkHistoryCardWidget(
                            order: order,
                            onTap: () => _handleOrderTap(order),
                          );
                        },
                      ),
                    ],

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 60),
        child: Column(
          children: [
            Icon(
              Icons.assignment_turned_in,
              size: 64,
              color: AppConstants.primaryColor.withOpacity(0.3),
            ),
            const SizedBox(height: 16),
            Text(
              'Tidak ada pesanan',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppConstants.textSecondary,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Belum ada pesanan yang selesai di periode ini',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppConstants.textSecondary.withOpacity(0.7),
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
