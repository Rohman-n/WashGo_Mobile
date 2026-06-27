import 'package:flutter/material.dart';
import '../../../utils/app_constants.dart';

class OrderActionButtons extends StatelessWidget {
  final String customerPhone;
  final double? latitude;
  final double? longitude;
  final VoidCallback onCall;
  final VoidCallback onWhatsApp;
  final VoidCallback onNavigation;
  final bool isLoading;

  const OrderActionButtons({
    super.key,
    required this.customerPhone,
    this.latitude,
    this.longitude,
    required this.onCall,
    required this.onWhatsApp,
    required this.onNavigation,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Hubungi Pelanggan',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            // Call button
            Expanded(
              child: _buildActionButton(
                context,
                'Telepon',
                Icons.phone,
                AppConstants.primaryColor,
                onCall,
              ),
            ),
            const SizedBox(width: 12),
            // WhatsApp button
            Expanded(
              child: _buildActionButton(
                context,
                'WhatsApp',
                Icons.chat,
                const Color(0xFF25D366), // WhatsApp green
                onWhatsApp,
              ),
            ),
            const SizedBox(width: 12),
            // Navigation button
            Expanded(
              child: _buildActionButton(
                context,
                'Navigasi',
                Icons.directions,
                const Color(0xFF4285F4), // Google Maps blue
                onNavigation,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionButton(
    BuildContext context,
    String label,
    IconData icon,
    Color color,
    VoidCallback onPressed,
  ) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: isLoading ? null : onPressed,
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
        child: Container(
          padding: const EdgeInsets.symmetric(
            vertical: AppConstants.paddingMedium,
            horizontal: AppConstants.paddingSmall,
          ),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
            border: Border.all(
              color: color,
              width: 1.5,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: color,
                size: 28,
              ),
              const SizedBox(height: 8),
              Text(
                label,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: color,
                      fontWeight: FontWeight.w600,
                    ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

