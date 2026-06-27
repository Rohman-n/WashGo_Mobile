import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/order.dart';
import '../../services/worker_service.dart';
import '../../utils/app_constants.dart';
import '../../utils/formatters.dart';
import 'widgets/order_status_timeline.dart';
import 'widgets/order_action_buttons.dart';
import 'widgets/order_location_view.dart';
import 'widgets/order_status_confirmation_dialog.dart';

class OrderActivePage extends StatefulWidget {
  final Order order;

  const OrderActivePage({
    super.key,
    required this.order,
  });

  @override
  State<OrderActivePage> createState() => _OrderActivePageState();
}

class _OrderActivePageState extends State<OrderActivePage> {
  late Order _currentOrder;
  bool _isLoading = false;
  final WorkerService _workerService = WorkerService();

  @override
  void initState() {
    super.initState();
    _currentOrder = widget.order;
  }

  Future<void> _updateOrderStatus(
    String statusTitle,
    String statusDescription,
    String buttonLabel,
    Future<bool> Function() updateFunction,
  ) async {
    showDialog(
      context: context,
      builder: (context) => OrderStatusConfirmationDialog(
        statusTitle: statusTitle,
        statusDescription: statusDescription,
        buttonLabel: buttonLabel,
        onConfirm: () async {
          setState(() => _isLoading = true);
          try {
            final success = await updateFunction();
            if (success && mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Status pesanan berhasil diperbarui'),
                  backgroundColor: AppConstants.successColor,
                ),
              );
              // Refresh order details
              final updatedOrder =
                  await _workerService.getOrderDetail(_currentOrder.id);
              if (updatedOrder != null && mounted) {
                setState(() => _currentOrder = updatedOrder);
              }
            } else if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Gagal memperbarui status pesanan'),
                  backgroundColor: AppConstants.errorColor,
                ),
              );
            }
          } finally {
            setState(() => _isLoading = false);
          }
        },
      ),
    );
  }

  Future<void> _handleCall() async {
    final url = 'tel:${_currentOrder.phoneNumber}';
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tidak dapat melakukan panggilan')),
        );
      }
    }
  }

  Future<void> _handleWhatsApp() async {
    final message = 'Halo ${_currentOrder.customerName}, saya sedang dalam perjalanan menuju lokasi Anda untuk pesanan WashGo.';
    final encodedMessage = Uri.encodeComponent(message);
    final phoneNumber = _currentOrder.phoneNumber.replaceAll(RegExp(r'[^\d]'), '');
    final url =
        'https://wa.me/$phoneNumber?text=$encodedMessage';
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('WhatsApp tidak tersedia')),
        );
      }
    }
  }

  Future<void> _handleNavigation() async {
    if (_currentOrder.latitude == null || _currentOrder.longitude == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Koordinat lokasi tidak tersedia')),
        );
      }
      return;
    }

    final googleMapsUrl =
        'https://www.google.com/maps/dir/?api=1&destination=${_currentOrder.latitude},${_currentOrder.longitude}';
    if (await canLaunchUrl(Uri.parse(googleMapsUrl))) {
      await launchUrl(Uri.parse(googleMapsUrl));
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Google Maps tidak tersedia')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pesanan Aktif'),
        backgroundColor: AppConstants.primaryColor,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.paddingMedium),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ===== SCENARIO 1: INCOMING ORDER (if status is pending) =====
              if (_currentOrder.status == OrderStatus.pending) ...[
                _buildIncomingOrderCard(),
                const SizedBox(height: 24),
              ],

              // ===== CUSTOMER DETAILS CARD =====
              _buildCustomerDetailsCard(),
              const SizedBox(height: 24),

              // ===== ORDER DETAILS CARD =====
              _buildOrderDetailsCard(),
              const SizedBox(height: 24),

              // ===== SCENARIO 2: ACTIVE ORDER STATUS TIMELINE =====
              if (_currentOrder.status != OrderStatus.pending &&
                  _currentOrder.status != OrderStatus.rejected) ...[
                Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      AppConstants.borderRadiusLarge,
                    ),
                    side: const BorderSide(
                      color: AppConstants.borderColor,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AppConstants.paddingLarge),
                    child: OrderStatusTimeline(
                      currentStatus: _currentOrder.status,
                      onDeparture: () => _updateOrderStatus(
                        'Berangkat Ke Lokasi',
                        'Anda akan memulai perjalanan menuju lokasi pelanggan',
                        'Berangkat Sekarang',
                        () => _workerService.updateOrderDeparture(_currentOrder.id),
                      ),
                      onArrived: () => _updateOrderStatus(
                        'Tiba di Lokasi',
                        'Anda telah sampai di lokasi pelanggan',
                        'Konfirmasi Kedatangan',
                        () => _workerService.updateOrderArrived(_currentOrder.id),
                      ),
                      onStartWork: () => _updateOrderStatus(
                        'Mulai Pengerjaan',
                        'Anda akan memulai proses pencucian',
                        'Mulai Pengerjaan',
                        () => _workerService.updateOrderStartWork(_currentOrder.id),
                      ),
                      onComplete: () => _updateOrderStatus(
                        'Pesanan Selesai',
                        'Konfirmasi bahwa pekerjaan telah selesai dan sempurna',
                        'Tandai Selesai',
                        () => _workerService.updateOrderComplete(_currentOrder.id),
                      ),
                      isLoading: _isLoading,
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // ===== LOCATION VIEW =====
                Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      AppConstants.borderRadiusLarge,
                    ),
                    side: const BorderSide(
                      color: AppConstants.borderColor,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AppConstants.paddingLarge),
                    child: OrderLocationView(
                      customerLocation: _currentOrder.customerLocation,
                      estimatedDistance: _currentOrder.estimatedDistance,
                      estimatedDuration: _currentOrder.estimatedDuration,
                      latitude: _currentOrder.latitude,
                      longitude: _currentOrder.longitude,
                      onNavigationTap: _handleNavigation,
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // ===== ACTION BUTTONS =====
                Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      AppConstants.borderRadiusLarge,
                    ),
                    side: const BorderSide(
                      color: AppConstants.borderColor,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AppConstants.paddingLarge),
                    child: OrderActionButtons(
                      customerPhone: _currentOrder.phoneNumber,
                      latitude: _currentOrder.latitude,
                      longitude: _currentOrder.longitude,
                      onCall: _handleCall,
                      onWhatsApp: _handleWhatsApp,
                      onNavigation: _handleNavigation,
                      isLoading: _isLoading,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],

              // ===== NOTES SECTION =====
              if (_currentOrder.notes != null && _currentOrder.notes!.isNotEmpty) ...[
                Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      AppConstants.borderRadiusLarge,
                    ),
                    side: const BorderSide(
                      color: AppConstants.borderColor,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AppConstants.paddingLarge),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.note,
                              color: AppConstants.primaryColor,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Catatan Pelanggan',
                              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(AppConstants.paddingMedium),
                          decoration: BoxDecoration(
                            color: AppConstants.primaryColor.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(
                              AppConstants.borderRadiusSmall,
                            ),
                          ),
                          child: Text(
                            _currentOrder.notes!,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],

              // ===== BACK BUTTON =====
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Kembali'),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIncomingOrderCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusLarge),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusLarge),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppConstants.primaryColor.withOpacity(0.1),
              AppConstants.accentColor.withOpacity(0.05),
            ],
          ),
        ),
        padding: const EdgeInsets.all(AppConstants.paddingLarge),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppConstants.primaryColor,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.notifications_active,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'Pesanan Baru!',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppConstants.primaryColor,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Quick info
            _buildQuickInfoRow(
              Icons.person,
              'Pelanggan',
              _currentOrder.customerName,
            ),
            const SizedBox(height: 12),
            _buildQuickInfoRow(
              Icons.local_car_wash,
              'Paket',
              _currentOrder.getPackageLabel(),
            ),
            const SizedBox(height: 12),
            _buildQuickInfoRow(
              Icons.location_on,
              'Jarak',
              _currentOrder.estimatedDistance,
            ),
            const SizedBox(height: 12),
            _buildQuickInfoRow(
              Icons.attach_money,
              'Tarif',
              CurrencyFormatter.formatCurrency(_currentOrder.price),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(
          icon,
          size: 20,
          color: AppConstants.primaryColor,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppConstants.textSecondary,
                    ),
              ),
              Text(
                value,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCustomerDetailsCard() {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(
          AppConstants.borderRadiusLarge,
        ),
        side: const BorderSide(
          color: AppConstants.borderColor,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.paddingLarge),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Detail Pelanggan',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            _buildDetailRow(
              context,
              'Nama',
              _currentOrder.customerName,
              Icons.person,
            ),
            const SizedBox(height: 12),
            _buildDetailRow(
              context,
              'Nomor Telepon',
              _currentOrder.phoneNumber,
              Icons.phone,
            ),
            const SizedBox(height: 12),
            _buildDetailRow(
              context,
              'Lokasi',
              _currentOrder.customerLocation,
              Icons.location_on,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderDetailsCard() {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(
          AppConstants.borderRadiusLarge,
        ),
        side: const BorderSide(
          color: AppConstants.borderColor,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.paddingLarge),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Detail Pesanan',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            _buildDetailRow(
              context,
              'Paket Layanan',
              _currentOrder.getPackageLabel(),
              Icons.local_car_wash,
            ),
            const SizedBox(height: 12),
            _buildDetailRow(
              context,
              'Jarak',
              _currentOrder.estimatedDistance,
              Icons.directions_car,
            ),
            const SizedBox(height: 12),
            _buildDetailRow(
              context,
              'Durasi Estimasi',
              '${_currentOrder.estimatedDuration.toInt()} menit',
              Icons.schedule,
            ),
            const SizedBox(height: 12),
            _buildDetailRow(
              context,
              'Tarif',
              CurrencyFormatter.formatCurrency(_currentOrder.price),
              Icons.attach_money,
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: _getStatusColor().withOpacity(0.1),
                borderRadius: BorderRadius.circular(
                  AppConstants.borderRadiusSmall,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.info,
                    size: 16,
                    color: _getStatusColor(),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _currentOrder.getStatusLabel(),
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: _getStatusColor(),
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(
    BuildContext context,
    String label,
    String value,
    IconData icon,
  ) {
    return Row(
      children: [
        Icon(
          icon,
          size: 20,
          color: AppConstants.primaryColor,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppConstants.textSecondary,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Color _getStatusColor() {
    switch (_currentOrder.status) {
      case OrderStatus.pending:
        return Colors.orange;
      case OrderStatus.accepted:
        return AppConstants.primaryColor;
      case OrderStatus.inProgress:
        return AppConstants.accentColor;
      case OrderStatus.completed:
        return AppConstants.successColor;
      case OrderStatus.rejected:
        return AppConstants.errorColor;
      case OrderStatus.cancelled:
        return AppConstants.textSecondary;
    }
  }
}
