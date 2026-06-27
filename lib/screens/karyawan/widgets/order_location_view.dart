import 'package:flutter/material.dart';
import '../../../utils/app_constants.dart';

class OrderLocationView extends StatelessWidget {
  final String customerLocation;
  final String estimatedDistance;
  final double estimatedDuration;
  final double? latitude;
  final double? longitude;
  final VoidCallback onNavigationTap;

  const OrderLocationView({
    super.key,
    required this.customerLocation,
    required this.estimatedDistance,
    required this.estimatedDuration,
    this.latitude,
    this.longitude,
    required this.onNavigationTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Informasi Lokasi',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 12),
        // Location card
        Container(
          decoration: BoxDecoration(
            color: AppConstants.primaryColor.withOpacity(0.05),
            borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
            border: Border.all(
              color: AppConstants.borderColor,
              width: 1,
            ),
          ),
          child: Column(
            children: [
              // Mock map area
              Container(
                height: 200,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppConstants.greyLight,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(AppConstants.borderRadiusMedium),
                    topRight: Radius.circular(AppConstants.borderRadiusMedium),
                  ),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Map placeholder
                    Icon(
                      Icons.map,
                      size: 80,
                      color: AppConstants.textSecondary.withOpacity(0.3),
                    ),
                    // Pin icon
                    Positioned(
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppConstants.primaryColor,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppConstants.primaryColor.withOpacity(0.3),
                              blurRadius: 8,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.location_on,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Location details
              Padding(
                padding: const EdgeInsets.all(AppConstants.paddingMedium),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Address
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 20,
                          color: AppConstants.primaryColor,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Alamat Tujuan',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: AppConstants.textSecondary,
                                    ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                customerLocation,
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
                    ),
                    const SizedBox(height: 16),

                    // Distance and duration
                    Row(
                      children: [
                        Expanded(
                          child: _buildInfoBox(
                            context,
                            Icons.directions_car,
                            'Jarak',
                            estimatedDistance,
                            AppConstants.primaryColor,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildInfoBox(
                            context,
                            Icons.schedule,
                            'Durasi',
                            '${estimatedDuration.toInt()} menit',
                            AppConstants.accentColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Navigation button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: onNavigationTap,
                        icon: const Icon(Icons.directions),
                        label: const Text('Buka di Google Maps'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppConstants.primaryColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            vertical: AppConstants.paddingMedium,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInfoBox(
    BuildContext context,
    IconData icon,
    String label,
    String value,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.paddingSmall),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusSmall),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            size: 20,
            color: color,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppConstants.textSecondary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: color,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

