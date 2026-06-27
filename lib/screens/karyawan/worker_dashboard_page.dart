import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../providers/auth_provider.dart';
import '../../providers/worker_dashboard_provider.dart';
import '../../models/incoming_order_notification.dart';
import '../../models/order.dart';
import 'widgets/incoming_order_modal.dart';
import 'widgets/order_timeline_item.dart';

class WorkerDashboardPage extends StatefulWidget {
  const WorkerDashboardPage({super.key});

  @override
  State<WorkerDashboardPage> createState() => _WorkerDashboardPageState();
}

class _WorkerDashboardPageState extends State<WorkerDashboardPage> {
  late WorkerDashboardProvider _dashboardProvider;
  bool _incomingOrderShown = false;
  
  StreamSubscription<DatabaseEvent>? _incomingOrderListener;
  late String _workerId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializePage();
    });
  }

  void _initializePage() async {
    _dashboardProvider = context.read<WorkerDashboardProvider>();
    _dashboardProvider.loadDashboard();
    
    final prefs = await SharedPreferences.getInstance();
    _workerId = prefs.getString('worker_id') ?? '';
    
    if (_workerId.isNotEmpty) {
      _setupFirebaseListeners();
    }
  }
  
  void _setupFirebaseListeners() {
    final database = FirebaseDatabase.instance.ref();
    
    _incomingOrderListener = database
        .child('workers/$_workerId/incoming_order')
        .onValue
        .listen(
      (event) {
        if (event.snapshot.exists && mounted) {
          final data = Map<String, dynamic>.from(
            event.snapshot.value as Map<dynamic, dynamic>,
          );
          
          final incomingOrder = IncomingOrderNotification.fromJson(data);
          
          if (!_incomingOrderShown) {
            _incomingOrderShown = true;
            _showIncomingOrderModal(incomingOrder);
          }
        }
      },
      onError: (error) {
        print('Error listening to incoming orders: $error');
      },
    );
  }
  
  @override
  void dispose() {
    _incomingOrderListener?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bgGray = const Color(0xFFF8FAFC);
    final primaryDark = const Color(0xFF0B214D);
    final primaryTeal = const Color(0xFF0D9488);

    return Scaffold(
      backgroundColor: bgGray,
      body: Consumer<WorkerDashboardProvider>(
        builder: (context, provider, child) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (provider.incomingOrder != null &&
                !_incomingOrderShown &&
                mounted) {
              _incomingOrderShown = true;
              _showIncomingOrderModal(provider.incomingOrder!);
            }
          });

          return RefreshIndicator(
            onRefresh: () => provider.refresh(),
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // 1. Profile Header
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 24,
                                backgroundImage: NetworkImage(
                                  context.watch<AuthProvider>().user?.profilePhoto ?? 
                                  'https://ui-avatars.com/api/?name=${context.watch<AuthProvider>().user?.name ?? 'Worker'}'
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      context.watch<AuthProvider>().user?.name ?? 'Karyawan',
                                      style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: primaryDark,
                                      ),
                                    ),
                                    Text(
                                      'Detailer', // TODO: Add role to WorkerModel if available
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey[700],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              // Active Toggle
                              GestureDetector(
                                onTap: () async {
                                  final newStatus = !provider.isAvailable;
                                  final success = await provider.toggleAvailability(newStatus);
                                  if (!success && mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(provider.errorMessage ?? 'Gagal mengubah status'),
                                        backgroundColor: Colors.red,
                                      ),
                                    );
                                  }
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE2E8F0),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 8,
                                        height: 8,
                                        decoration: BoxDecoration(
                                          color: provider.isAvailable ? primaryTeal : Colors.red,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        provider.isAvailable ? 'Aktif' : 'Off',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                          color: primaryDark,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      Icon(Icons.keyboard_arrow_down, size: 16, color: primaryDark),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          
                          const SizedBox(height: 32),
                          
                          // 2. Stats
                          _buildStatsRow(provider, primaryDark, primaryTeal),

                          const SizedBox(height: 32),
                          
                          // 3. Timeline Title
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Jadwal Hari Ini',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: primaryDark,
                                ),
                              ),
                              Icon(Icons.filter_list, color: primaryDark),
                            ],
                          ),
                          
                          const SizedBox(height: 16),
                          
                          // 4. Timeline List
                          if (provider.isLoading && provider.stats == null)
                            const Center(child: Padding(
                              padding: EdgeInsets.all(32.0),
                              child: CircularProgressIndicator(),
                            ))
                          else if (provider.todayOrders.isEmpty)
                            Center(
                              child: Padding(
                                padding: const EdgeInsets.all(32.0),
                                child: Text('Tidak ada jadwal hari ini.', style: TextStyle(color: Colors.grey)),
                              ),
                            )
                          else
                            _buildTimelineList(provider.todayOrders),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatsRow(WorkerDashboardProvider provider, Color primaryDark, Color primaryTeal) {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'SELESAI', 
            provider.stats?.doneCount.toString() ?? '0', 
            primaryDark, 28
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            'AKTIF', 
            provider.stats?.activeCount.toString() ?? '0', 
            primaryTeal, 28
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            'EARNINGS', 
            'Rp ${((provider.stats?.earningToday ?? 0) / 1000).toStringAsFixed(0)}k', 
            primaryDark, 16
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, Color valueColor, double valueFontSize) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: Colors.grey,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: valueFontSize,
              fontWeight: FontWeight.bold,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineList(List<Order> orders) {
    // Sort logic: Aktif (inProgress, accepted) -> Dijadwalkan (pending) -> Selesai (completed)
    int _getStatusWeight(OrderStatus status) {
      if (status == OrderStatus.inProgress || status == OrderStatus.accepted) return 0;
      if (status == OrderStatus.pending) return 1;
      if (status == OrderStatus.completed) return 2;
      return 3;
    }

    final sortedOrders = List<Order>.from(orders);
    sortedOrders.sort((a, b) {
      int weightA = _getStatusWeight(a.status);
      int weightB = _getStatusWeight(b.status);
      if (weightA != weightB) {
        return weightA.compareTo(weightB);
      }
      return DateTime.parse(a.orderTime).compareTo(DateTime.parse(b.orderTime));
    });

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: sortedOrders.length,
      padding: EdgeInsets.zero,
      itemBuilder: (context, index) {
        final order = sortedOrders[index];
        final isLast = index == sortedOrders.length - 1;
        return OrderTimelineItem(
          order: order,
          isLast: isLast,
        );
      },
    );
  }

  void _showIncomingOrderModal(IncomingOrderNotification incomingOrder) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => IncomingOrderModal(
        customerName: incomingOrder.customerName,
        servicePackage: incomingOrder.servicePackage,
        estimatedDistance: incomingOrder.estimatedDistance ?? '0 km',
        estimatedDuration: double.tryParse(incomingOrder.estimatedDuration.toString()) ?? 0,
        customerLocation: incomingOrder.customerLocation ?? 'Lokasi tidak tersedia',
        phoneNumber: incomingOrder.phoneNumber ?? '',
        price: double.tryParse(incomingOrder.price.toString()) ?? 0,
        orderTime: incomingOrder.formattedTime ?? 'Baru saja',
        notes: incomingOrder.notes,
        onAccept: () async {
          try {
            final response = await _dashboardProvider.acceptIncomingOrder();
            if (response && mounted) {
              final database = FirebaseDatabase.instance.ref();
              await database.child('workers/$_workerId/incoming_order').remove();
              _incomingOrderShown = false;
              Navigator.of(context).pop();
            }
          } catch (e) {
            print('Error accepting order: $e');
          }
        },
        onReject: () async {
          try {
            final response = await _dashboardProvider.rejectIncomingOrder();
            if (response && mounted) {
              final database = FirebaseDatabase.instance.ref();
              await database.child('workers/$_workerId/incoming_order').remove();
              _incomingOrderShown = false;
            }
          } catch (e) {
            print('Error rejecting order: $e');
          }
        },
      ),
    );
  }
}
