import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../models/order.dart';
import '../../../providers/order_tracking_provider.dart';

class WorkerInfoPanel extends StatelessWidget {
  final Order order;
  final WorkerLocation? workerLocation;
  final String timeEstimate;

  const WorkerInfoPanel({
    super.key,
    required this.order,
    required this.workerLocation,
    required this.timeEstimate,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Worker info row
          Row(
            children: [
              // Worker avatar
              CircleAvatar(
                radius: 32,
                backgroundImage: order.workerAvatar != null
                    ? NetworkImage(order.workerAvatar!)
                    : null,
                child: order.workerAvatar == null
                    ? const Icon(Icons.person, size: 32)
                    : null,
              ),
              const SizedBox(width: 12),
              // Worker details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order.workerName ?? 'Pekerja',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    // Rating
                    Row(
                      children: [
                        ...List.generate(
                          5,
                          (index) => Icon(
                            index < (order.workerRating ?? 0).floor()
                                ? Icons.star
                                : Icons.star_border,
                            size: 16,
                            color: Colors.amber,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          order.workerRating?.toStringAsFixed(1) ?? '0.0',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Action buttons
              Column(
                children: [
                  _buildActionButton(
                    context,
                    icon: Icons.phone,
                    onPressed: () => _launchPhone(order.phoneNumber),
                  ),
                  const SizedBox(height: 8),
                  _buildActionButton(
                    context,
                    icon: Icons.chat_bubble_outline,
                    onPressed: () => _launchWhatsApp(order.phoneNumber),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 12),
          // Time estimate
          Row(
            children: [
              Icon(
                Icons.schedule,
                color: Theme.of(context).primaryColor,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Estimasi Waktu Tiba',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const Spacer(),
              Text(
                '~$timeEstimate menit lagi',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).primaryColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(
    BuildContext context, {
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Theme.of(context).primaryColor.withOpacity(0.1),
      ),
      child: IconButton(
        icon: Icon(icon, color: Theme.of(context).primaryColor),
        iconSize: 20,
        onPressed: onPressed,
        splashRadius: 20,
      ),
    );
  }

  Future<void> _launchPhone(String phoneNumber) async {
    final uri = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> _launchWhatsApp(String phoneNumber) async {
    // Remove leading 0 and add country code if not present
    String cleanPhone = phoneNumber.replaceAll(RegExp(r'\D'), '');
    if (cleanPhone.startsWith('0')) {
      cleanPhone = '62${cleanPhone.substring(1)}';
    } else if (!cleanPhone.startsWith('62')) {
      cleanPhone = '62$cleanPhone';
    }

    final message = 'Halo, saya ingin menanyakan tentang pesanan saya.';
    final uri = Uri.parse(
      'https://wa.me/$cleanPhone?text=${Uri.encodeComponent(message)}',
    );
    
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}

