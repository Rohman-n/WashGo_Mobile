import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:firebase_database/firebase_database.dart';
import '../../config/app_colors.dart';
import '../../services/worker_service.dart';
import '../../models/order.dart';
import 'worker_documentation_upload_page.dart';

class WorkerActiveOrderPage extends StatefulWidget {
  final String orderId;

  const WorkerActiveOrderPage({
    super.key,
    required this.orderId,
  });

  @override
  State<WorkerActiveOrderPage> createState() => _WorkerActiveOrderPageState();
}

class _WorkerActiveOrderPageState extends State<WorkerActiveOrderPage> {
  final _workerService = WorkerService();
  
  Order? _orderData;
  bool _isLoading = true;
  int _currentStep = 0;
  
  final List<String> _statusSteps = [
    'on_the_way',
    'arrived',
    'in_progress',
    'completed',
  ];
  
  final List<String> _stepLabels = [
    'Berangkat',
    'Tiba di Lokasi',
    'Mulai Pengerjaan',
    'Selesai',
  ];

  @override
  void initState() {
    super.initState();
    _loadOrderData();
  }

  Future<void> _loadOrderData() async {
    setState(() => _isLoading = true);
    
    try {
      _orderData = await _workerService.getOrderDetail(widget.orderId);
      
      _updateCurrentStep();
    } catch (e) {
      print('Error loading order: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _updateCurrentStep() {
    final status = _orderData?.status.toString().split('.').last ?? '';
    _currentStep = _statusSteps.indexOf(status);
    if (_currentStep < 0) _currentStep = 0;
  }

  Future<void> _updateStatus(int stepIndex) async {
    final status = _statusSteps[stepIndex];
    final label = _stepLabels[stepIndex];
    
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi'),
        content: Text('Konfirmasi: kamu sudah $label?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Ya, Konfirmasi'),
          ),
        ],
      ),
    );
    
    if (confirmed != true) return;
    
    try {
      // Update via API
      // await _workerService.updateOrderStatus(widget.orderId, status);
      
      // Update Firebase for real-time
      await FirebaseDatabase.instance
          .ref('orders/${widget.orderId}/status')
          .set(status);
      
      setState(() {
        // Assume API takes care of updating status in Order model or we refetch
        // For now just update current step visually
        _currentStep = stepIndex;
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Status diupdate: $label'),
            backgroundColor: Colors.green,
          ),
        );
      }
      
      // Jika selesai, navigate ke documentation upload
      if (stepIndex == _statusSteps.length - 1) {
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => WorkerDocumentationUploadPage(
                orderId: widget.orderId,
              ),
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

  Future<void> _openNavigation() async {
    final lat = -6.2088; // Default mock lat
    final lng = 106.8456; // Default mock lng
    
    if (lat == null || lng == null) return;
    
    final url = Uri.parse('https://www.google.com/maps/dir/?api=1&destination=$lat,$lng');
    
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _callCustomer() async {
    final phone = '081234567890'; // Mock phone, not in Order model
    if (phone == null) return;
    
    final url = Uri.parse('tel:$phone');
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    }
  }

  Future<void> _openWhatsApp() async {
    final phone = '081234567890'; // Mock phone
    if (phone == null) return;
    
    final url = Uri.parse('https://wa.me/$phone');
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        title: Text(
          'Pesanan Aktif',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildOrderInfoCard(),
                  const SizedBox(height: 16),
                  _buildMapCard(),
                  const SizedBox(height: 16),
                  _buildStepperCard(),
                  const SizedBox(height: 16),
                  _buildContactButtons(),
                ],
              ),
            ),
    );
  }

  Widget _buildOrderInfoCard() {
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  _orderData?.customerName ?? '',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.phone, color: Colors.green),
                onPressed: _callCustomer,
              ),
            ],
          ),
          const Divider(),
          _buildInfoRow(Icons.local_car_wash, _orderData?.getPackageLabel() ?? ''),
          _buildInfoRow(Icons.directions_car, _orderData?.vehicleType ?? ''),
          _buildInfoRow(Icons.location_on, _orderData?.address ?? ''),
          // Notes not available in Order model
        ],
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

  Widget _buildMapCard() {
    final lat = -6.2088; // Mock lat
    final lng = 106.8456; // Mock lng
    
    return Container(
      height: 180,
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
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          children: [
            GoogleMap(
              initialCameraPosition: CameraPosition(
                target: LatLng(lat, lng),
                zoom: 15,
              ),
              markers: {
                Marker(
                  markerId: const MarkerId('customer'),
                  position: LatLng(lat, lng),
                ),
              },
              zoomControlsEnabled: false,
              myLocationButtonEnabled: false,
            ),
            Positioned(
              bottom: 12,
              right: 12,
              child: ElevatedButton.icon(
                onPressed: _openNavigation,
                icon: const Icon(Icons.navigation),
                label: const Text('Buka Navigasi'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepperCard() {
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Status Pengerjaan',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          ...List.generate(_stepLabels.length, (index) {
            final isCompleted = index < _currentStep;
            final isCurrent = index == _currentStep;
            final isNext = index == _currentStep + 1;
            
            return _buildStepItem(
              label: _stepLabels[index],
              isCompleted: isCompleted,
              isCurrent: isCurrent,
              isLast: index == _stepLabels.length - 1,
              onTap: isNext ? () => _updateStatus(index) : null,
            );
          }),
        ],
      ),
    );
  }

  Widget _buildStepItem({
    required String label,
    required bool isCompleted,
    required bool isCurrent,
    required bool isLast,
    VoidCallback? onTap,
  }) {
    return Column(
      children: [
        Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: isCompleted || isCurrent ? AppColors.primary : Colors.grey[300],
                shape: BoxShape.circle,
              ),
              child: Icon(
                isCompleted ? Icons.check : Icons.circle,
                color: Colors.white,
                size: 16,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: isCurrent ? FontWeight.w600 : FontWeight.normal,
                  color: isCompleted || isCurrent ? Colors.black87 : Colors.grey,
                ),
              ),
            ),
            if (onTap != null)
              ElevatedButton(
                onPressed: onTap,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                ),
                child: const Text('Konfirmasi'),
              ),
          ],
        ),
        if (!isLast)
          Container(
            margin: const EdgeInsets.only(left: 16, top: 4, bottom: 4),
            width: 2,
            height: 24,
            color: isCompleted ? AppColors.primary : Colors.grey[300],
          ),
      ],
    );
  }

  Widget _buildContactButtons() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _callCustomer,
            icon: const Icon(Icons.phone),
            label: const Text('Telepon'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: _openWhatsApp,
            icon: const Icon(Icons.chat),
            label: const Text('WhatsApp'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),
      ],
    );
  }
}
