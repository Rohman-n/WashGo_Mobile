import 'package:flutter/material.dart';
import '../../../models/order.dart';
import '../../../utils/format_utils.dart';
import '../review_page.dart';

class OrderHistoryCard extends StatelessWidget {
  final Order order;
  final VoidCallback onTap;
  final VoidCallback? onReorderPressed;

  const OrderHistoryCard({
    super.key,
    required this.order,
    required this.onTap,
    this.onReorderPressed,
  });

  @override
  Widget build(BuildContext context) {
    if (order.status == OrderStatus.inProgress || order.status == OrderStatus.accepted) {
      return _buildActiveCard(context);
    } else if (order.status == OrderStatus.pending) {
      return _buildScheduledCard(context);
    } else if (order.status == OrderStatus.completed) {
      return _buildCompletedCard(context);
    } else {
      return _buildCancelledCard(context);
    }
  }

  // --- 1. ACTIVE ORDER (MENUJU LOKASI) ---
  Widget _buildActiveCard(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: Colors.white,
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 2))
            ],
          ),
          child: Column(
            children: [
              // Header with image and gradient
              Container(
                height: 100,
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16),
                    topRight: Radius.circular(16),
                  ),
                  image: const DecorationImage(
                    image: NetworkImage('https://images.unsplash.com/photo-1520340356584-f9917d1e5103?auto=format&fit=crop&w=600&q=80'),
                    fit: BoxFit.cover,
                  ),
                ),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(16),
                      topRight: Radius.circular(16),
                    ),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.white.withOpacity(0.8),
                        Colors.white,
                      ],
                    ),
                  ),
                  padding: const EdgeInsets.all(16),
                  alignment: Alignment.topRight,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E40AF),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.circle, color: Colors.blue, size: 8),
                        SizedBox(width: 4),
                        Text('MENUJU LOKASI', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),
              ),
              // Body
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(order.packageName ?? order.getPackageLabel(), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(Icons.directions_car, size: 14, color: Colors.grey),
                                  const SizedBox(width: 4),
                                  Expanded(child: Text(order.orderCode ?? 'Mobil', style: TextStyle(color: Colors.grey[600], fontSize: 12))),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text('Rp', style: TextStyle(fontSize: 16, color: Color(0xFF0B214D), fontWeight: FontWeight.bold)),
                            Text(CurrencyUtils.formatCurrency(order.price).replaceAll('Rp', '').trim(), style: const TextStyle(fontSize: 20, color: Color(0xFF0B214D), fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Text(DateTimeUtils.formatDateTimeIndonesian(DateTime.parse(order.orderTime)).split(' ').take(3).join(' '), style: const TextStyle(fontSize: 12)),
                        const SizedBox(width: 16),
                        const Icon(Icons.access_time, size: 14),
                        const SizedBox(width: 4),
                        Text('${DateTime.parse(order.orderTime).hour.toString().padLeft(2, '0')}:${DateTime.parse(order.orderTime).minute.toString().padLeft(2, '0')} WIB', style: const TextStyle(fontSize: 12)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: onTap,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFE6F0FF),
                              foregroundColor: const Color(0xFF0B214D),
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: const [
                                Icon(Icons.visibility, size: 16),
                                SizedBox(width: 8),
                                Text('Lihat Detail', style: TextStyle(fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {},
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF0B214D),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: const [
                                Icon(Icons.chat_bubble_outline, size: 16),
                                SizedBox(width: 8),
                                Text('Hubungi Mitra', style: TextStyle(fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- 2. SCHEDULED ORDER ---
  Widget _buildScheduledCard(BuildContext context) {
    return _buildStandardCard(
      context: context,
      icon: Icons.local_car_wash,
      iconBg: const Color(0xFFE6F0FF),
      iconColor: const Color(0xFF0B214D),
      badgeText: 'Dijadwalkan',
      badgeBg: const Color(0xFFE6F0FF),
      badgeColor: const Color(0xFF475569),
      showButtons: false,
    );
  }

  // --- 3. COMPLETED ORDER ---
  Widget _buildCompletedCard(BuildContext context) {
    return _buildStandardCard(
      context: context,
      icon: Icons.ac_unit,
      iconBg: const Color(0xFFE6F0FF),
      iconColor: const Color(0xFF0B214D),
      badgeText: 'Selesai',
      badgeBg: const Color(0xFF4ADE80), // Green bg
      badgeColor: Colors.white,
      showButtons: true,
      button1Text: 'Beri Ulasan',
      button1Icon: Icons.star_border,
      button1Bg: const Color(0xFFE6F0FF),
      button1Color: const Color(0xFF0B214D),
      onButton1Tap: () {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (context) => const ReviewPage(),
        );
      },
      button2Text: 'Pesan Lagi',
      button2Icon: Icons.refresh,
      button2Bg: const Color(0xFF0B214D),
      button2Color: Colors.white,
      onButton2Tap: onReorderPressed,
    );
  }

  // --- 4. CANCELLED ORDER ---
  Widget _buildCancelledCard(BuildContext context) {
    return _buildStandardCard(
      context: context,
      icon: Icons.motorcycle,
      iconBg: const Color(0xFFE6F0FF),
      iconColor: const Color(0xFF0B214D),
      badgeText: 'Dibatalkan',
      badgeBg: const Color(0xFFFFE4E6),
      badgeColor: const Color(0xFFE11D48),
      showButtons: false,
    );
  }

  // --- HELPER FOR STANDARD CARDS ---
  Widget _buildStandardCard({
    required BuildContext context,
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String badgeText,
    required Color badgeBg,
    required Color badgeColor,
    required bool showButtons,
    String? button1Text,
    IconData? button1Icon,
    Color? button1Bg,
    Color? button1Color,
    VoidCallback? onButton1Tap,
    String? button2Text,
    IconData? button2Icon,
    Color? button2Bg,
    Color? button2Color,
    VoidCallback? onButton2Tap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
               BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 2))
            ],
          ),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: iconBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, color: iconColor),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(child: Text(order.packageName ?? order.getPackageLabel(), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: badgeBg,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(order.statusLabel ?? badgeText, style: TextStyle(color: badgeColor, fontSize: 10, fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(order.orderCode ?? 'Mobil', style: TextStyle(color: Colors.grey[600], fontSize: 12)), 
                            Text(CurrencyUtils.formatCurrency(order.price), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            const Icon(Icons.calendar_today, size: 12, color: Colors.grey),
                            const SizedBox(width: 4),
                            Text(DateTimeUtils.formatDateTimeIndonesian(DateTime.parse(order.orderTime)).split(' ').take(3).join(' '), style: const TextStyle(fontSize: 12, color: Colors.grey)), 
                            const SizedBox(width: 16),
                            const Icon(Icons.access_time, size: 12, color: Colors.grey),
                            const SizedBox(width: 4),
                            Text('${DateTime.parse(order.orderTime).hour.toString().padLeft(2, '0')}:${DateTime.parse(order.orderTime).minute.toString().padLeft(2, '0')} WIB', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (showButtons) ...[
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: onButton1Tap,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: button1Bg,
                          foregroundColor: button1Color,
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(button1Icon, size: 16),
                            const SizedBox(width: 8),
                            Text(button1Text!, style: const TextStyle(fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: onButton2Tap,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: button2Bg,
                          foregroundColor: button2Color,
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(button2Icon, size: 16),
                            const SizedBox(width: 8),
                            Text(button2Text!, style: const TextStyle(fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
