import 'package:flutter/material.dart';
import '../../../models/order.dart';

class OrderTimelineItem extends StatelessWidget {
  final Order order;
  final bool isLast;

  const OrderTimelineItem({
    super.key,
    required this.order,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    // Styling colors
    final Color primaryDark = const Color(0xFF0B214D);
    final Color primaryTeal = const Color(0xFF0D9488);
    final Color cyanColor = const Color(0xFF42DBF3); // For badge
    final Color greyColor = const Color(0xFFCBD5E1);

    bool isActive = order.status == OrderStatus.inProgress || order.status == OrderStatus.accepted;
    bool isScheduled = order.status == OrderStatus.pending;
    bool isCompleted = order.status == OrderStatus.completed;

    // Default to scheduled styling if unknown
    Color lineColor = isCompleted ? greyColor : (isActive ? primaryTeal : primaryDark);
    Color dotColor = lineColor;
    
    // Card styling
    Color cardBorderColor = isActive ? primaryTeal : const Color(0xFFE2E8F0);
    double cardBorderWidth = isActive ? 1.5 : 1.0;
    Color cardBgColor = Colors.white;

    // Badge styling
    Color badgeBgColor = isCompleted 
        ? const Color(0xFFE2E8F0) 
        : (isActive ? cyanColor : primaryDark);
    Color badgeTextColor = isCompleted 
        ? const Color(0xFF64748B) 
        : (isActive ? primaryDark : Colors.white);
    String badgeText = isCompleted 
        ? 'SELESAI' 
        : (isActive ? 'Sedang Berlangsung' : 'DIJADWALKAN');

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Timeline Left Side
          SizedBox(
            width: 32,
            child: Stack(
              alignment: Alignment.topCenter,
              children: [
                // Line
                Container(
                  width: 1,
                  color: isLast ? Colors.transparent : greyColor.withOpacity(0.5),
                ),
                // Custom colored line for the current item
                if (!isLast)
                  Container(
                    width: 1,
                    height: double.infinity,
                    color: lineColor.withOpacity(0.3),
                  ),
                // Dot
                Positioned(
                  top: 36, // Adjust to align with the center of the card visually
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: dotColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // 2. Card Content
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 24.0, right: 8.0),
              child: Container(
                decoration: BoxDecoration(
                  color: cardBgColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: cardBorderColor, width: cardBorderWidth),
                  boxShadow: isActive
                      ? [
                          BoxShadow(
                            color: primaryTeal.withOpacity(0.1),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          )
                        ]
                      : [],
                ),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Top row: Time and Badge
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _formatTime(),
                          style: TextStyle(
                            color: isActive ? primaryTeal : (isCompleted ? Colors.grey[500] : primaryDark),
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: badgeBgColor,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            badgeText,
                            style: TextStyle(
                              color: badgeTextColor,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    
                    // Name
                    Text(
                      order.customerName,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: isCompleted ? Colors.grey[700] : primaryDark,
                      ),
                    ),
                    
                    // Additional info for Active status
                    if (isActive) ...[
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            order.getPackageLabel(), // "Wash & Interior"
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 12,
                            ),
                          ),
                          Row(
                            children: [
                              Text(
                                'Update',
                                style: TextStyle(
                                  color: primaryDark,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Icon(Icons.chevron_right, size: 16, color: primaryDark),
                            ],
                          ),
                        ],
                      ),
                    ]
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime() {
    try {
      final time = DateTime.parse(order.orderTime);
      return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')} WIB';
    } catch (e) {
      return '--:-- WIB';
    }
  }
}
