import 'package:flutter/material.dart';
import '../../../utils/app_constants.dart';

class WorkHistorySummaryWidget extends StatelessWidget {
  final int totalOrders;
  final double totalEarnings;
  final double averageRating;
  final String periodLabel;

  const WorkHistorySummaryWidget({
    super.key,
    required this.totalOrders,
    required this.totalEarnings,
    required this.averageRating,
    required this.periodLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusLarge),
        side: const BorderSide(
          color: AppConstants.borderColor,
          width: 1,
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusLarge),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppConstants.primaryColor.withOpacity(0.08),
              AppConstants.accentColor.withOpacity(0.04),
            ],
          ),
        ),
        padding: const EdgeInsets.all(AppConstants.paddingLarge),
        child: Column(
          children: [
            // Period Label
            Padding(
              padding: const EdgeInsets.only(bottom: AppConstants.paddingMedium),
              child: Row(
                children: [
                  Icon(
                    Icons.calendar_today,
                    size: 16,
                    color: AppConstants.textSecondary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    periodLabel,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppConstants.textSecondary,
                          fontSize: 12,
                        ),
                  ),
                ],
              ),
            ),

            // Summary Grid (3 columns)
            GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: AppConstants.paddingMedium,
              crossAxisSpacing: AppConstants.paddingMedium,
              childAspectRatio: 1.0,
              children: [
                _buildSummaryCard(
                  context,
                  icon: Icons.assignment,
                  label: 'Pesanan',
                  value: totalOrders.toString(),
                  color: AppConstants.primaryColor,
                ),
                _buildSummaryCard(
                  context,
                  icon: Icons.payments,
                  label: 'Pendapatan',
                  value: 'Rp${_formatCurrency(totalEarnings)}',
                  color: AppConstants.successColor,
                  isSubtext: true,
                ),
                _buildSummaryCard(
                  context,
                  icon: Icons.star,
                  label: 'Rating',
                  value: averageRating.toStringAsFixed(1),
                  color: Colors.amber,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    required Color color,
    bool isSubtext = false,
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
        children: [
          Icon(
            icon,
            size: 28,
            color: color,
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppConstants.textSecondary,
                  fontSize: 11,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: isSubtext ? 12 : 16,
                  color: color,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  String _formatCurrency(double value) {
    if (value >= 1000000) {
      return '${(value / 1000000).toStringAsFixed(1)}jt';
    } else if (value >= 1000) {
      return '${(value / 1000).toStringAsFixed(0)}rb';
    }
    return value.toStringAsFixed(0);
  }
}

