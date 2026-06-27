import 'package:flutter/material.dart';
import '../../../utils/app_constants.dart';

class StatusAvailabilityToggle extends StatefulWidget {
  final bool isAvailable;
  final Function(bool) onStatusChanged;
  final bool isLoading;

  const StatusAvailabilityToggle({
    super.key,
    required this.isAvailable,
    required this.onStatusChanged,
    this.isLoading = false,
  });

  @override
  State<StatusAvailabilityToggle> createState() =>
      _StatusAvailabilityToggleState();
}

class _StatusAvailabilityToggleState extends State<StatusAvailabilityToggle>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 0.9, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.elasticOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _toggleStatus() {
    if (!widget.isLoading) {
      _animationController.forward(from: 0.0);
      widget.onStatusChanged(!widget.isAvailable);
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = widget.isAvailable
        ? AppConstants.successColor
        : AppConstants.textSecondary;
    final statusLabel = widget.isAvailable
        ? 'Siap Menerima Pesanan'
        : 'Tidak Tersedia';

    return ScaleTransition(
      scale: _scaleAnimation,
      child: Container(
        padding: const EdgeInsets.all(AppConstants.paddingMedium),
        decoration: BoxDecoration(
          color: statusColor.withOpacity(0.08),
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
          border: Border.all(
            color: statusColor.withOpacity(0.2),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Status Info
            Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: statusColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Status Ketersediaan',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppConstants.textSecondary,
                            fontSize: 11,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      statusLabel,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            color: statusColor,
                          ),
                    ),
                  ],
                ),
              ],
            ),

            // Toggle Switch
            Switch(
              value: widget.isAvailable,
              onChanged: widget.isLoading ? null : (_) => _toggleStatus(),
              activeThumbColor: AppConstants.successColor,
              inactiveThumbColor: AppConstants.textSecondary,
              inactiveTrackColor: AppConstants.textSecondary.withOpacity(0.3),
            ),
          ],
        ),
      ),
    );
  }
}

