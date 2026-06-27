import 'package:flutter/material.dart';
import '../../../utils/app_constants.dart';

class PerformanceStatsWidget extends StatelessWidget {
  final int totalOrdersCompleted;
  final int ordersThisMonth;
  final double acceptanceRate;
  final double averageRating;

  const PerformanceStatsWidget({
    super.key,
    required this.totalOrdersCompleted,
    required this.ordersThisMonth,
    required this.acceptanceRate,
    required this.averageRating,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppConstants.paddingMedium),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Header
          Text(
            'Statistik Performa',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
          ),
          const SizedBox(height: AppConstants.paddingMedium),

          // 2x2 Grid of Stats
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: AppConstants.paddingMedium,
            crossAxisSpacing: AppConstants.paddingMedium,
            childAspectRatio: 1.0,
            children: [
              _buildStatCard(
                context,
                icon: Icons.assignment_turned_in,
                label: 'Total Selesai',
                value: totalOrdersCompleted.toString(),
                color: AppConstants.primaryColor,
                unit: 'pesanan',
              ),
              _buildStatCard(
                context,
                icon: Icons.calendar_today,
                label: 'Bulan Ini',
                value: ordersThisMonth.toString(),
                color: AppConstants.accentColor,
                unit: 'pesanan',
              ),
              _buildStatCard(
                context,
                icon: Icons.trending_up,
                label: 'Tingkat Penerimaan',
                value: acceptanceRate.toStringAsFixed(0),
                color: AppConstants.successColor,
                unit: '%',
              ),
              _buildStatCard(
                context,
                icon: Icons.star,
                label: 'Rating Rata-rata',
                value: averageRating.toStringAsFixed(1),
                color: Colors.amber,
                unit: '/5',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    required Color color,
    required String unit,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.paddingMedium),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
        border: Border.all(
          color: color.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon
          Icon(
            icon,
            size: 28,
            color: color,
          ),
          const SizedBox(height: 8),

          // Label
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppConstants.textSecondary,
                  fontSize: 11,
                ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 6),

          // Value Row
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: color,
                    ),
              ),
              const SizedBox(width: 4),
              Text(
                unit,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppConstants.textSecondary,
                      fontSize: 10,
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

