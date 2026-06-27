import 'package:flutter/material.dart';
import '../../../models/order.dart';

class OrderStatusStepper extends StatelessWidget {
  final OrderStatus currentStatus;
  final Map<String, DateTime> statusTimestamps;

  const OrderStatusStepper({
    super.key,
    required this.currentStatus,
    required this.statusTimestamps,
  });

  @override
  Widget build(BuildContext context) {
    final steps = _getStatusSteps();
    final currentIndex = _getCurrentStepIndex();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Text(
            'Status Pesanan',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Row(
            children: List.generate(
              steps.length,
              (index) => _buildStepItem(
                context,
                step: steps[index],
                isActive: index <= currentIndex,
                isCompleted: index < currentIndex,
                isLast: index == steps.length - 1,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStepItem(
    BuildContext context, {
    required Map<String, dynamic> step,
    required bool isActive,
    required bool isCompleted,
    required bool isLast,
  }) {
    final Color statusColor = isCompleted 
        ? Colors.green 
        : isActive 
          ? Colors.blue 
          : Colors.grey[300]!;

    return Row(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Status badge
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: statusColor.withOpacity(0.2),
                border: Border.all(
                  color: statusColor,
                  width: 2,
                ),
              ),
              child: Center(
                child: isCompleted
                    ? const Icon(Icons.check, color: Colors.green, size: 24)
                    : Icon(
                      step['icon'] as IconData,
                      color: statusColor,
                      size: 24,
                    ),
              ),
            ),
            const SizedBox(height: 8),
            // Status label
            SizedBox(
              width: 60,
              child: Text(
                step['label'] as String,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                  color: statusColor,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            // Timestamp
            if (statusTimestamps.containsKey(step['key']))
              Padding(
                padding: const EdgeInsets.only(top: 4.0),
                child: Text(
                  _formatTime(statusTimestamps[step['key']]!),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey[600],
                    fontSize: 10,
                  ),
                ),
              ),
          ],
        ),
        if (!isLast)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: SizedBox(
              width: 30,
              height: 3,
              child: Container(
                color: isCompleted ? Colors.green : Colors.grey[300],
              ),
            ),
          ),
      ],
    );
  }

  List<Map<String, dynamic>> _getStatusSteps() {
    return [
      {
        'key': 'confirmed',
        'label': 'Dikonfirmasi',
        'icon': Icons.check_circle_outline,
      },
      {
        'key': 'departed',
        'label': 'Berangkat',
        'icon': Icons.directions_car,
      },
      {
        'key': 'arrived',
        'label': 'Tiba',
        'icon': Icons.location_on,
      },
      {
        'key': 'in_progress',
        'label': 'Pengerjaan',
        'icon': Icons.build,
      },
      {
        'key': 'completed',
        'label': 'Selesai',
        'icon': Icons.check_circle,
      },
    ];
  }

  int _getCurrentStepIndex() {
    switch (currentStatus) {
      case OrderStatus.pending:
        return 0;
      case OrderStatus.accepted:
        return 0;
      case OrderStatus.inProgress:
        return 3;
      case OrderStatus.completed:
        return 4;
      case OrderStatus.rejected:
        return 0;
      case OrderStatus.cancelled:
        return 0;
    }
  }

  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    if (dateTime.day == now.day &&
        dateTime.month == now.month &&
        dateTime.year == now.year) {
      return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
    }
    return '${dateTime.day}/${dateTime.month}';
  }
}

