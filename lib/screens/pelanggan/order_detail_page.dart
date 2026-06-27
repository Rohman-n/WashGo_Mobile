import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/order.dart';
import '../../providers/order_history_provider.dart';
import '../../utils/app_constants.dart';
import '../../utils/format_utils.dart';
import 'widgets/review_sheet.dart';

class OrderDetailPage extends StatefulWidget {
  final int orderId;

  const OrderDetailPage({
    super.key,
    required this.orderId,
  });

  @override
  State<OrderDetailPage> createState() => _OrderDetailPageState();
}

class _OrderDetailPageState extends State<OrderDetailPage> {
  late OrderHistoryProvider _provider;

  @override
  void initState() {
    super.initState();
    _provider = Provider.of<OrderHistoryProvider>(context, listen: false);
    
    // Fetch order detail jika tidak sudah ada
    if (_provider.selectedOrder?.id != widget.orderId) {
      _provider.fetchOrderDetail(widget.orderId);
    }
    
    // Fetch review jika order sudah selesai
    final order = _provider.selectedOrder;
    if (order?.status == OrderStatus.completed) {
      _provider.fetchOrderReview(widget.orderId);
    }
  }

  Color _getStatusColor(OrderStatus status) {
    switch (status) {
      case OrderStatus.completed:
        return AppConstants.successColor;
      case OrderStatus.inProgress:
        return AppConstants.accentColor;
      case OrderStatus.cancelled:
        return AppConstants.errorColor;
      case OrderStatus.rejected:
        return AppConstants.errorColor;
      case OrderStatus.accepted:
        return AppConstants.warningColor;
      case OrderStatus.pending:
        return AppConstants.greyMedium;
    }
  }

  void _showPhotoFullScreen(String photoUrl) {
    Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false,
        barrierDismissible: true,
        pageBuilder: (context, animation, secondaryAnimation) {
          return Scaffold(
            backgroundColor: Colors.black87,
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              iconTheme: const IconThemeData(color: Colors.white),
            ),
            body: Center(
              child: InteractiveViewer(
                child: Image.network(photoUrl),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        _provider.clearSelectedOrder();
        return true;
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Detail Pesanan'),
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              _provider.clearSelectedOrder();
              Navigator.pop(context);
            },
          ),
        ),
        body: Consumer<OrderHistoryProvider>(
          builder: (context, provider, child) {
            if (provider.isLoading && provider.selectedOrder == null) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            final order = provider.selectedOrder;
            if (order == null) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 64,
                      color: AppConstants.errorColor,
                    ),
                    const SizedBox(height: 16),
                    const Text('Gagal memuat detail pesanan'),
                    if (provider.errorMessage != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          provider.errorMessage!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppConstants.textSecondary,
                          ),
                        ),
                      ),
                  ],
                ),
              );
            }

            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Status card
                  Container(
                    margin: const EdgeInsets.all(AppConstants.paddingMedium),
                    padding: const EdgeInsets.all(AppConstants.paddingMedium),
                    decoration: BoxDecoration(
                      color: _getStatusColor(order.status).withOpacity(0.1),
                      border: Border.all(
                        color: _getStatusColor(order.status),
                        width: 1.5,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _getStatusIcon(order.status),
                          color: _getStatusColor(order.status),
                          size: 24,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                order.statusLabel ?? order.getStatusLabel(),
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: _getStatusColor(order.status),
                                ),
                              ),
                              if (order.completedAt != null)
                                Text(
                                  DateTimeUtils.formatDateTimeIndonesian(
                                    order.completedAt!,
                                  ),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppConstants.textSecondary,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Banner ulasan jika belum diulas
                  if (order.status == OrderStatus.completed && !order.hasReview)
                    Container(
                      margin: const EdgeInsets.symmetric(
                        horizontal: AppConstants.paddingMedium,
                        vertical: AppConstants.paddingSmall,
                      ),
                      padding: const EdgeInsets.all(AppConstants.paddingMedium),
                      decoration: BoxDecoration(
                        color: AppConstants.warningColor.withOpacity(0.1),
                        border: Border.all(
                          color: AppConstants.warningColor,
                          width: 1,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Bagaimana pengalaman kamu?',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: AppConstants.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'Ulasan membantu kami meningkatkan layanan',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: AppConstants.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          SizedBox(
                            height: 32,
                            child: ElevatedButton(
                              onPressed: () {
                                ReviewSheet.show(context, order);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppConstants.warningColor,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                              ),
                              child: const Text(
                                'Beri Ulasan',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  // Detail pesanan
                  Padding(
                    padding: const EdgeInsets.all(AppConstants.paddingMedium),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Detail Pesanan',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppConstants.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildDetailRow('Nomor Pesanan', order.orderCode ?? '#${order.id}'),
                        _buildDetailRow(
                          'Paket Layanan',
                          order.packageName ?? order.getPackageLabel(),
                        ),
                        _buildDetailRow(
                          'Tanggal Pesanan',
                          DateTimeUtils.formatDateTimeIndonesian(
                            DateTime.parse(order.orderTime),
                          ),
                        ),
                        _buildDetailRow(
                          'Lokasi',
                          order.customerLocation,
                        ),
                        _buildDetailRow(
                          'Estimasi Durasi',
                          '${order.estimatedDuration.toInt()} jam',
                        ),
                        _buildDetailRow(
                          'Jarak',
                          order.estimatedDistance,
                        ),
                        if (order.notes != null && order.notes!.isNotEmpty)
                          _buildDetailRow(
                            'Catatan',
                            order.notes!,
                          ),
                      ],
                    ),
                  ),
                  // Worker info jika ada
                  if (order.workerName != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppConstants.paddingMedium,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 16),
                          const Text(
                            'Tim Profesional',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppConstants.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(
                              AppConstants.paddingMedium,
                            ),
                            decoration: BoxDecoration(
                              color: AppConstants.greyLight,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 24,
                                  backgroundImage: order.workerAvatar != null
                                      ? NetworkImage(order.workerAvatar!)
                                      : null,
                                  child: order.workerAvatar == null
                                      ? Text(
                                          order.workerName!.isNotEmpty
                                              ? order.workerName!
                                                  .substring(0, 1)
                                              : '?',
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        )
                                      : null,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        order.workerName ?? 'Pekerja',
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: AppConstants.textPrimary,
                                        ),
                                      ),
                                      const Text(
                                        'Tim Profesional WashGo',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: AppConstants.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  // Documentation photos
                  if (order.documentationPhotos.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppConstants.paddingMedium,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 24),
                          const Text(
                            'Foto Dokumentasi',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppConstants.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisSpacing: 8,
                              crossAxisSpacing: 8,
                              childAspectRatio: 1,
                            ),
                            itemCount: order.documentationPhotos.length,
                            itemBuilder: (context, index) {
                              final photoUrl = order.documentationPhotos[index];
                              return GestureDetector(
                                onTap: () => _showPhotoFullScreen(photoUrl),
                                child: Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: AppConstants.borderColor,
                                      width: 1,
                                    ),
                                  ),
                                  child: Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      ClipRRect(
                                        borderRadius:
                                            BorderRadius.circular(7),
                                        child: Image.network(
                                          photoUrl,
                                          fit: BoxFit.cover,
                                          errorBuilder: (context, error,
                                              stackTrace) {
                                            return Container(
                                              color: AppConstants.greyLight,
                                              child: const Center(
                                                child: Icon(
                                                  Icons.image_not_supported,
                                                  color: AppConstants
                                                      .textSecondary,
                                                ),
                                              ),
                                            );
                                          },
                                          loadingBuilder: (context, child,
                                              loadingProgress) {
                                            if (loadingProgress == null) {
                                              return child;
                                            }
                                            return Container(
                                              color: AppConstants.greyLight,
                                              child: const Center(
                                                child:
                                                    CircularProgressIndicator(),
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                      Positioned(
                                        top: 8,
                                        right: 8,
                                        child: Container(
                                          padding: const EdgeInsets.all(4),
                                          decoration: BoxDecoration(
                                            color: Colors.black54,
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(
                                            Icons.zoom_in,
                                            color: Colors.white,
                                            size: 16,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  // Summary harga
                  Container(
                    margin: const EdgeInsets.all(AppConstants.paddingMedium),
                    padding: const EdgeInsets.all(AppConstants.paddingMedium),
                    decoration: BoxDecoration(
                      color: AppConstants.greyLight,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Ringkasan Pembayaran',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppConstants.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildPriceRow(
                          'Layanan',
                          CurrencyUtils.formatCurrency(order.price),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          height: 1,
                          color: AppConstants.borderColor,
                        ),
                        const SizedBox(height: 12),
                        _buildPriceRow(
                          'Total',
                          CurrencyUtils.formatCurrency(order.price),
                          isBold: true,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: AppConstants.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppConstants.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceRow(String label, String value, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: AppConstants.textPrimary,
            fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            color: isBold ? AppConstants.primaryColor : AppConstants.textPrimary,
            fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ],
    );
  }

  IconData _getStatusIcon(OrderStatus status) {
    switch (status) {
      case OrderStatus.completed:
        return Icons.check_circle;
      case OrderStatus.inProgress:
        return Icons.local_shipping;
      case OrderStatus.cancelled:
        return Icons.cancel;
      case OrderStatus.rejected:
        return Icons.cancel;
      case OrderStatus.accepted:
        return Icons.assignment;
      case OrderStatus.pending:
        return Icons.schedule;
    }
  }
}
