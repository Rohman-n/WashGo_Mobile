import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/order_history_provider.dart';
import '../../utils/app_constants.dart';
import 'widgets/order_history_card.dart';
import 'order_detail_page.dart';
import '../../models/order.dart';

class OrderHistoryPage extends StatefulWidget {
  const OrderHistoryPage({super.key});

  @override
  State<OrderHistoryPage> createState() => _OrderHistoryPageState();
}

class _OrderHistoryPageState extends State<OrderHistoryPage> {
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);

    // Fetch all orders on init
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<OrderHistoryProvider>(context, listen: false);
      provider.fetchActiveOrders();
      provider.fetchCompletedOrders();
      provider.fetchCancelledOrders();
    });
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final provider = Provider.of<OrderHistoryProvider>(context, listen: false);
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 500) {
      if (!provider.isLoadingMore) {
        if (provider.hasMoreActive) provider.loadMoreActiveOrders();
        if (provider.hasMoreCompleted) provider.loadMoreCompletedOrders();
        if (provider.hasMoreCancelled) provider.loadMoreCancelledOrders();
      }
    }
  }

  void _navigateToDetail(int orderId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => OrderDetailPage(orderId: orderId),
      ),
    );
  }

  void _handleReorder(int orderId) async {
    final provider = Provider.of<OrderHistoryProvider>(context, listen: false);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Pesan Ulang?'),
        content: const Text('Anda akan membuat pesanan baru dengan paket yang sama.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Membuat pesanan ulang...')),
              );

              final order = await provider.reorderOrder(orderId);
              if (order != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Pesanan berhasil dibuat ulang')),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(provider.errorMessage ?? 'Gagal membuat pesanan ulang')),
                );
              }
            },
            child: const Text('Pesan Ulang'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final primaryDark = const Color(0xFF0B214D);
    final bgGray = const Color(0xFFF8FAFC);

    return Scaffold(
      backgroundColor: bgGray,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.menu, color: primaryDark),
          onPressed: () {},
        ),
        title: Text(
          'Riwayat Pesanan',
          style: TextStyle(
            color: primaryDark,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.person_outline, color: primaryDark),
            onPressed: () {},
          ),
        ],
      ),
      body: Consumer<OrderHistoryProvider>(
        builder: (context, provider, child) {
          // Gabungkan semua pesanan
          List<Order> allOrders = [
            ...provider.activeOrders,
            ...provider.completedOrders,
            ...provider.cancelledOrders
          ];

          // Urutkan berdasarkan waktu pemesanan (terbaru di atas)
          allOrders.sort((a, b) => DateTime.parse(b.orderTime).compareTo(DateTime.parse(a.orderTime)));

          final isLoading = provider.isLoading && allOrders.isEmpty;

          if (isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (allOrders.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.history,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Belum ada riwayat pesanan',
                    style: TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.only(top: 16, bottom: 32),
            itemCount: allOrders.length + (provider.isLoadingMore ? 1 : 0),
            itemBuilder: (context, index) {
              if (index == allOrders.length) {
                return const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              final order = allOrders[index];

              return OrderHistoryCard(
                order: order,
                onTap: () => _navigateToDetail(order.id),
                onReorderPressed: () => _handleReorder(order.id),
              );
            },
          );
        },
      ),
    );
  }
}
