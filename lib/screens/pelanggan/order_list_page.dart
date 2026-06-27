import 'package:flutter/material.dart';
import '../../models/order.dart';
import '../../services/order_service.dart';
import 'package:intl/intl.dart';

class OrderListPage extends StatefulWidget {
  const OrderListPage({super.key});

  @override
  State<OrderListPage> createState() => _OrderListPageState();
}

class _OrderListPageState extends State<OrderListPage> {
  late PageController _pageController;
  int _selectedIndex = 0;
  List<Order> _orders = [];
  bool _isLoading = true;

  final List<String> _statuses = ['active', 'completed', 'cancelled'];
  final List<String> _labels = ['Aktif', 'Selesai', 'Dibatalkan'];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 0);
    _loadOrders();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _loadOrders() async {
    setState(() => _isLoading = true);
    final result = await OrderService.getOrderHistory(
      status: _statuses[_selectedIndex],
      page: 1,
    );
    if (mounted) {
      setState(() {
        _orders = result.orders;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pesanan'),
        elevation: 0,
      ),
      body: Column(
        children: [
          // Tab buttons
          SizedBox(
            height: 50,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              itemCount: _labels.length,
              itemBuilder: (context, index) {
                final isSelected = _selectedIndex == index;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: FilterChip(
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() => _selectedIndex = index);
                      _loadOrders();
                    },
                    label: Text(_labels[index]),
                  ),
                );
              },
            ),
          ),

          // Orders list
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _orders.isEmpty
                    ? Center(
                        child: Text('Tidak ada pesanan ${_labels[_selectedIndex].toLowerCase()}'),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _orders.length,
                        itemBuilder: (context, index) {
                          final order = _orders[index];
                          return _buildOrderCard(order);
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderCard(Order order) {
    final currencyFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  order.orderCode ?? 'Order #${order.id}',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                Chip(
                  label: Text(order.statusLabel ?? order.status.toString().split('.').last),
                  backgroundColor: Colors.blue.withOpacity(0.3),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              order.customerLocation,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  currencyFormat.format(order.price),
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                TextButton.icon(
                  onPressed: () {
                    Navigator.pushNamed(
                      context,
                      '/order-tracking',
                      arguments: order.id,
                    );
                  },
                  icon: const Icon(Icons.location_on, size: 16),
                  label: const Text('Lacak'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
