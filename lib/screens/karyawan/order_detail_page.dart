import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:io';
import '../../models/order.dart';
import '../../utils/app_constants.dart';
import '../../utils/formatters.dart';
import 'widgets/order_customer_info_widget.dart';
import 'widgets/order_location_info_widget.dart';
import 'widgets/order_package_info_widget.dart';
import 'widgets/order_vehicle_info_widget.dart';
import 'widgets/order_photo_documentation_widget.dart';

class OrderDetailPage extends StatefulWidget {
  final Order order;
  final String? vehicleType;
  final String? plateNumber;
  final String? vehicleColor;
  final List<String>? checklistItems;
  final String? locationNotes;

  const OrderDetailPage({
    super.key,
    required this.order,
    this.vehicleType,
    this.plateNumber,
    this.vehicleColor,
    this.checklistItems,
    this.locationNotes,
  });

  @override
  State<OrderDetailPage> createState() => _OrderDetailPageState();
}

class _OrderDetailPageState extends State<OrderDetailPage> {
  File? _beforePhoto;
  File? _afterPhoto;
  bool _isUploadingPhotos = false;

  @override
  void initState() {
    super.initState();
  }

  Future<void> _handleCall() async {
    final url = 'tel:${widget.order.phoneNumber}';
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

  Future<void> _handleNavigation() async {
    if (widget.order.latitude == null || widget.order.longitude == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Koordinat lokasi tidak tersedia')),
        );
      }
      return;
    }

    final googleMapsUrl =
        'https://www.google.com/maps/dir/?api=1&destination=${widget.order.latitude},${widget.order.longitude}';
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

  void _handlePhotoSelected(File file, String type) {
    setState(() {
      if (type == 'before') {
        _beforePhoto = file;
      } else {
        _afterPhoto = file;
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Foto $type berhasil dipilih'),
        backgroundColor: AppConstants.successColor,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _uploadPhotos() async {
    if (_beforePhoto == null && _afterPhoto == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih minimal satu foto untuk diupload'),
          backgroundColor: AppConstants.errorColor,
        ),
      );
      return;
    }

    setState(() => _isUploadingPhotos = true);

    try {
      // TODO: Implement photo upload to backend
      // Example:
      // await WorkerService.uploadOrderPhotos(
      //   orderId: widget.order.id,
      //   beforePhoto: _beforePhoto,
      //   afterPhoto: _afterPhoto,
      // );

      await Future.delayed(const Duration(seconds: 2)); // Simulate upload

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Foto berhasil diupload'),
            backgroundColor: AppConstants.successColor,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal mengupload foto: $e'),
            backgroundColor: AppConstants.errorColor,
          ),
        );
      }
    } finally {
      setState(() => _isUploadingPhotos = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Default values for demonstration
    final vehicleType = widget.vehicleType ?? 'Toyota Avanza';
    final plateNumber = widget.plateNumber ?? 'B 1234 XYZ';
    final vehicleColor = widget.vehicleColor ?? 'Putih';
    final checklistItems = widget.checklistItems ??
        [
          'Cuci eksterior kendaraan',
          'Cuci interior/kabin',
          'Bersihkan kaca depan dan belakang',
          'Vacuum kursi dan karpet',
          'Poles dashboard',
        ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Pesanan'),
        backgroundColor: AppConstants.primaryColor,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.paddingMedium),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ===== ORDER HEADER =====
              _buildOrderHeader(context),
              const SizedBox(height: 24),

              // ===== CUSTOMER INFO =====
              OrderCustomerInfoWidget(
                customerName: widget.order.customerName,
                phoneNumber: widget.order.phoneNumber,
                onCallTap: _handleCall,
              ),
              const SizedBox(height: 24),

              // ===== LOCATION INFO =====
              OrderLocationInfoWidget(
                address: widget.order.customerLocation,
                locationNotes: widget.locationNotes,
                latitude: widget.order.latitude,
                longitude: widget.order.longitude,
                onMapsTap: _handleNavigation,
              ),
              const SizedBox(height: 24),

              // ===== PACKAGE INFO =====
              OrderPackageInfoWidget(
                packageName: widget.order.getPackageLabel(),
                packageDescription:
                    'Layanan cuci mobil profesional dengan detail lengkap',
                checklistItems: checklistItems,
                estimatedDuration: widget.order.estimatedDuration,
              ),
              const SizedBox(height: 24),

              // ===== VEHICLE INFO =====
              OrderVehicleInfoWidget(
                vehicleType: vehicleType,
                plateNumber: plateNumber,
                color: vehicleColor,
              ),
              const SizedBox(height: 24),

              // ===== STATUS INFO =====
              _buildStatusCard(context),
              const SizedBox(height: 24),

              // ===== PHOTO DOCUMENTATION =====
              OrderPhotoDocumentationWidget(
                onPhotoSelected: _handlePhotoSelected,
                beforePhoto: _beforePhoto,
                afterPhoto: _afterPhoto,
                isLoading: _isUploadingPhotos,
              ),
              const SizedBox(height: 20),

              // ===== UPLOAD PHOTOS BUTTON =====
              if (_beforePhoto != null || _afterPhoto != null) ...[
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _isUploadingPhotos ? null : _uploadPhotos,
                    icon: _isUploadingPhotos
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : const Icon(Icons.cloud_upload),
                    label: Text(_isUploadingPhotos ? 'Mengupload...' : 'Upload Foto'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppConstants.successColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        vertical: AppConstants.paddingMedium,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppConstants.borderRadiusMedium,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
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

  Widget _buildOrderHeader(BuildContext context) {
    final orderTime = DateTime.parse(widget.order.orderTime);
    final formattedTime = TimeFormatter.formatTime(orderTime);
    final formattedDate = TimeFormatter.formatDate(orderTime);

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusLarge),
        side: const BorderSide(
          color: AppConstants.borderColor,
          width: 1,
        ),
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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Nomor Pesanan',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppConstants.textSecondary,
                            fontSize: 12,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '#${widget.order.id}',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            fontSize: 20,
                            color: AppConstants.primaryColor,
                          ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: _getStatusColor().withOpacity(0.2),
                    borderRadius: BorderRadius.circular(
                      AppConstants.borderRadiusSmall,
                    ),
                  ),
                  child: Text(
                    widget.order.getStatusLabel(),
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: _getStatusColor(),
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Icon(
                  Icons.access_time,
                  size: 16,
                  color: AppConstants.textSecondary,
                ),
                const SizedBox(width: 8),
                Text(
                  '$formattedDate - $formattedTime',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppConstants.textSecondary,
                        fontSize: 13,
                      ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusCard(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusLarge),
        side: const BorderSide(
          color: AppConstants.borderColor,
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.paddingLarge),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Icon(
                  Icons.info,
                  size: 24,
                  color: AppConstants.primaryColor,
                ),
                const SizedBox(width: 8),
                Text(
                  'Status Pesanan',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Status Display
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppConstants.paddingMedium),
              decoration: BoxDecoration(
                color: _getStatusColor().withOpacity(0.1),
                borderRadius: BorderRadius.circular(
                  AppConstants.borderRadiusMedium,
                ),
                border: Border.all(
                  color: _getStatusColor().withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: _getStatusColor(),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      widget.order.getStatusLabel(),
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: _getStatusColor(),
                          ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Last Update
            Row(
              children: [
                Icon(
                  Icons.schedule,
                  size: 16,
                  color: AppConstants.textSecondary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Update terakhir: ${TimeFormatter.formatRelativeTime(DateTime.parse(widget.order.orderTime))}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppConstants.textSecondary,
                          fontSize: 12,
                        ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor() {
    switch (widget.order.status) {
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
