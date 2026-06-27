import 'package:flutter/material.dart';
import '../../../models/order.dart';
import '../../../utils/app_constants.dart';

class OrderStatusTimeline extends StatelessWidget {
  final OrderStatus currentStatus;
  final VoidCallback onDeparture;
  final VoidCallback onArrived;
  final VoidCallback onStartWork;
  final VoidCallback onComplete;
  final bool isLoading;

  const OrderStatusTimeline({
    super.key,
    required this.currentStatus,
    required this.onDeparture,
    required this.onArrived,
    required this.onStartWork,
    required this.onComplete,
    this.isLoading = false,
  });

  bool _isStatusActive(OrderStatus status) {
    final statusOrder = [
      OrderStatus.accepted,
      OrderStatus.inProgress,
      OrderStatus.completed,
    ];
    return statusOrder.indexOf(currentStatus) >= statusOrder.indexOf(status);
  }

  bool _isStatusCurrent(OrderStatus status) {
    return currentStatus == status;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Progress Pesanan',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 20),
        // Timeline
        _buildTimelineItem(
          context,
          'Berangkat',
          'Perjalanan ke lokasi pelanggan',
          OrderStatus.accepted,
          onDeparture,
          Icons.directions_car,
        ),
        _buildTimelineDivider(),
        _buildTimelineItem(
          context,
          'Tiba di Lokasi',
          'Sampai di tempat pelanggan',
          OrderStatus.inProgress,
          onArrived,
          Icons.location_on,
        ),
        _buildTimelineDivider(),
        _buildTimelineItem(
          context,
          'Mulai Pengerjaan',
          'Mulai proses pencucian',
          OrderStatus.inProgress,
          onStartWork,
          Icons.local_car_wash,
        ),
        _buildTimelineDivider(),
        _buildTimelineItem(
          context,
          'Selesai',
          'Pesanan selesai dikerjakan',
          OrderStatus.completed,
          onComplete,
          Icons.check_circle,
        ),
      ],
    );
  }

  Widget _buildTimelineItem(
    BuildContext context,
    String title,
    String subtitle,
    OrderStatus status,
    VoidCallback onTap,
    IconData icon,
  ) {
    final isActive = _isStatusActive(status);
    final isCurrent = _isStatusCurrent(status);

    return GestureDetector(
      onTap: isActive && !isLoading ? onTap : null,
      child: Container(
        padding: const EdgeInsets.all(AppConstants.paddingMedium),
        decoration: BoxDecoration(
          color: isActive
              ? (isCurrent
                  ? AppConstants.primaryColor.withOpacity(0.1)
                  : AppConstants.successColor.withOpacity(0.05))
              : AppConstants.greyLight,
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
          border: Border.all(
            color: isActive
                ? (isCurrent ? AppConstants.primaryColor : AppConstants.successColor)
                : AppConstants.borderColor,
            width: isCurrent ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            // Icon circle
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: isActive
                    ? (isCurrent ? AppConstants.primaryColor : AppConstants.successColor)
                    : AppConstants.textSecondary.withOpacity(0.3),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: Colors.white,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            // Text content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: isActive ? Colors.black : AppConstants.textSecondary,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppConstants.textSecondary,
                        ),
                  ),
                ],
              ),
            ),
            // Status badge
            if (isCurrent)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppConstants.primaryColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Aktif',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              )
            else if (isActive)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppConstants.successColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Selesai',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              )
            else
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppConstants.textSecondary.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Tertunda',
                  style: TextStyle(
                    color: AppConstants.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimelineDivider() {
    return Padding(
      padding: const EdgeInsets.only(left: 28, top: 8, bottom: 8),
      child: Container(
        width: 2,
        height: 24,
        color: AppConstants.borderColor,
      ),
    );
  }
}

