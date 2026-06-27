import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:intl/intl.dart';
import '../../models/worker_model.dart';
import '../../services/worker_auth_service.dart';
import '../../services/worker_location_service.dart';
import '../../services/worker_service.dart';
import '../../config/app_colors.dart';
import '../../utils/currency_formatter.dart';
import 'worker_active_order_page.dart';
import 'worker_history_page.dart';
import 'worker_login_page.dart';

class WorkerDashboardPageV2 extends StatefulWidget {
  const WorkerDashboardPageV2({super.key});

  @override
  State<WorkerDashboardPageV2> createState() => _WorkerDashboardPageV2State();
}

class _WorkerDashboardPageV2State extends State<WorkerDashboardPageV2> {
  final _workerAuthService = WorkerAuthService();
  final _workerLocationService = WorkerLocationService();
  final _workerService = WorkerService();
  
  WorkerModel? _worker;
  WorkerDailyStats? _stats;
  List<Map<String, dynamic>> _todayOrders = [];
  final int _notificationCount = 0;
  bool _isLoading = true;
  bool _isAvailable = false;
  
  StreamSubscription<DatabaseEvent>? _incomingOrderListener;
  OverlayEntry? _incomingOrderOverlay;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _incomingOrderListener?.cancel();
    _incomingOrderOverlay?.remove();
    if (_isAvailable) {
      _workerLocationService.stopLocationTracking();
    }
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    
    try {
      // Load worker data
      _worker = await _workerAuthService.getWorkerData();
      if (_worker != null) {
        _isAvailable = _worker!.isAvailable;
        
        // Load stats
        _stats = await _workerService.getTodayStats();
        
        // Load today orders
        _todayOrders = await _workerService.getTodayOrders();
        
        // Setup Firebase listener
        _setupIncomingOrderListener();
        
        // Start location tracking if available
        if (_isAvailable) {
          await _workerLocationService.startLocationTracking(_worker!.id);
        }
      }
    } catch (e) {
      print('Error loading data: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _setupIncomingOrderListener() {
    if (_worker == null) return;
    
    final database = FirebaseDatabase.instance.ref();
    _incomingOrderListener = database
        .child('workers/${_worker!.id}/incoming_order')
        .onValue
        .listen((event) {
      if (event.snapshot.exists && mounted) {
        final data = Map<String, dynamic>.from(
          event.snapshot.value as Map<dynamic, dynamic>,
        );
        _showIncomingOrderModal(IncomingOrderData.fromJson(data));
      }
    });
  }

  Future<void> _toggleAvailability(bool value) async {
    try {
      await _workerAuthService.updateAvailabilityStatus(value);
      
      setState(() => _isAvailable = value);
      
      if (value) {
        // Start location tracking
        await _workerLocationService.startLocationTracking(_worker!.id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Status: Siap Menerima Pesanan'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        // Stop location tracking
        await _workerLocationService.stopLocationTracking();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Status: Tidak Tersedia'),
              backgroundColor: Colors.grey,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal update status: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showIncomingOrderModal(IncomingOrderData order) {
    _incomingOrderOverlay?.remove();
    
    _incomingOrderOverlay = OverlayEntry(
      builder: (context) => _IncomingOrderModal(
        order: order,
        onAccept: () async {
          _incomingOrderOverlay?.remove();
          _incomingOrderOverlay = null;
          
          try {
            await _workerService.acceptOrder(order.orderId);
            
            // Clear Firebase node
            await FirebaseDatabase.instance
                .ref('workers/${_worker!.id}/incoming_order')
                .remove();
            
            if (mounted) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => WorkerActiveOrderPage(
                    orderId: order.orderId,
                  ),
                ),
              );
            }
          } catch (e) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Gagal terima pesanan: $e'),
                  backgroundColor: Colors.red,
                ),
              );
            }
          }
        },
        onReject: () async {
          _incomingOrderOverlay?.remove();
          _incomingOrderOverlay = null;
          
          try {
            await _workerService.rejectOrder(order.orderId);
            
            // Clear Firebase node
            await FirebaseDatabase.instance
                .ref('workers/${_worker!.id}/incoming_order')
                .remove();
          } catch (e) {
            print('Error rejecting order: $e');
          }
        },
      ),
    );
    
    Overlay.of(context).insert(_incomingOrderOverlay!);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _worker?.name ?? 'Karyawan',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: _isAvailable ? Colors.green : Colors.grey,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  _isAvailable ? 'Tersedia' : 'Tidak Tersedia',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          // Notification Icon
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_outlined),
                onPressed: () {
                  // TODO: Navigate to notifications
                },
              ),
              if (_notificationCount > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 16,
                      minHeight: 16,
                    ),
                    child: Text(
                      _notificationCount.toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
          
          // Status Toggle
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Switch(
              value: _isAvailable,
              onChanged: _toggleAvailability,
              activeThumbColor: Colors.green,
              inactiveThumbColor: Colors.grey,
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Summary Cards
                    _buildSummaryCards(),
                    
                    const SizedBox(height: 24),
                    
                    // Timeline Section
                    _buildTimelineSection(),
                  ],
                ),
              ),
            ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history),
            label: 'Riwayat',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
        onTap: (index) {
          if (index == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const WorkerHistoryPage(),
              ),
            );
          } else if (index == 2) {
            _showProfileMenu();
          }
        },
      ),
    );
  }

  Widget _buildSummaryCards() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Ringkasan Hari Ini',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildSummaryCard(
                title: 'Selesai',
                value: _stats?.doneCount.toString() ?? '0',
                icon: Icons.check_circle,
                color: Colors.green,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildSummaryCard(
                title: 'Aktif',
                value: _stats?.activeCount.toString() ?? '0',
                icon: Icons.pending_actions,
                color: Colors.orange,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildSummaryCard(
                title: 'Pendapatan',
                value: CurrencyFormatter.formatToK(_stats?.todayEarnings ?? 0),
                icon: Icons.attach_money,
                color: Colors.blue,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSummaryCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Pesanan Hari Ini',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        if (_todayOrders.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                children: [
                  Icon(
                    Icons.inbox_outlined,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Belum ada pesanan hari ini',
                    style: GoogleFonts.poppins(
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _todayOrders.length,
            itemBuilder: (context, index) {
              final order = _todayOrders[index];
              return _buildOrderItem(order);
            },
          ),
      ],
    );
  }

  Widget _buildOrderItem(Map<String, dynamic> order) {
    final time = order['time'] ?? '';
    final customerName = order['customer_name'] ?? '';
    final status = order['status'] ?? '';
    
    Color statusColor;
    String statusText;
    
    switch (status) {
      case 'completed':
        statusColor = Colors.green;
        statusText = 'Selesai';
        break;
      case 'in_progress':
        statusColor = Colors.orange;
        statusText = 'Dalam Proses';
        break;
      case 'on_the_way':
        statusColor = Colors.blue;
        statusText = 'Dalam Perjalanan';
        break;
      default:
        statusColor = Colors.grey;
        statusText = 'Pending';
    }
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 40,
            decoration: BoxDecoration(
              color: statusColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  time,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  customerName,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              statusText,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: statusColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showProfileMenu() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.person),
              title: const Text('Profil Saya'),
              onTap: () {
                Navigator.pop(context);
                // TODO: Navigate to profile
              },
            ),
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text('Pengaturan'),
              onTap: () {
                Navigator.pop(context);
                // TODO: Navigate to settings
              },
            ),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Logout', style: TextStyle(color: Colors.red)),
              onTap: () async {
                Navigator.pop(context);
                await _workerAuthService.logout();
                if (mounted) {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(
                      builder: (context) => const WorkerLoginPage(),
                    ),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

// Incoming Order Modal Widget
class _IncomingOrderModal extends StatefulWidget {
  final IncomingOrderData order;
  final VoidCallback onAccept;
  final VoidCallback onReject;

  const _IncomingOrderModal({
    required this.order,
    required this.onAccept,
    required this.onReject,
  });

  @override
  State<_IncomingOrderModal> createState() => _IncomingOrderModalState();
}

class _IncomingOrderModalState extends State<_IncomingOrderModal> {
  late int _countdown;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _countdown = 60;
    _startCountdown();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startCountdown() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_countdown > 0) {
        setState(() => _countdown--);
      } else {
        timer.cancel();
        widget.onReject();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isUrgent = _countdown <= 10;
    
    return Material(
      color: Colors.black54,
      child: Center(
        child: Container(
          margin: const EdgeInsets.all(24),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Countdown Timer
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: isUrgent ? Colors.red : AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    _countdown.toString(),
                    style: GoogleFonts.poppins(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              
              const SizedBox(height: 24),
              
              Text(
                'Pesanan Masuk!',
                style: GoogleFonts.poppins(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              
              const SizedBox(height: 16),
              
              _buildInfoRow(Icons.person, widget.order.customerName),
              _buildInfoRow(Icons.local_car_wash, widget.order.packageName),
              _buildInfoRow(
                Icons.location_on,
                '${widget.order.distance.toStringAsFixed(1)} km',
              ),
              _buildInfoRow(
                Icons.access_time,
                DateFormat('HH:mm').format(widget.order.orderTime),
              ),
              
              const SizedBox(height: 24),
              
              // Buttons
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: widget.onReject,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey[300],
                        foregroundColor: Colors.black87,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        'Tolak',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: widget.onAccept,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        'TERIMA PESANAN',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey[600]),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.poppins(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}
