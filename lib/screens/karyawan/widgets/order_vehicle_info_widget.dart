import 'package:flutter/material.dart';
import '../../../utils/app_constants.dart';

class OrderVehicleInfoWidget extends StatelessWidget {
  final String vehicleType;
  final String plateNumber;
  final String color;

  const OrderVehicleInfoWidget({
    super.key,
    required this.vehicleType,
    required this.plateNumber,
    required this.color,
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
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.paddingLarge),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Icon(
                  Icons.directions_car,
                  size: 24,
                  color: AppConstants.primaryColor,
                ),
                const SizedBox(width: 8),
                Text(
                  'Kendaraan Pelanggan',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Vehicle Info Grid
            Column(
              children: [
                // Vehicle Type
                _buildInfoRow(
                  context,
                  Icons.car_rental,
                  'Jenis Kendaraan',
                  vehicleType,
                  AppConstants.primaryColor,
                ),
                const SizedBox(height: 16),

                // Plate Number
                _buildInfoRow(
                  context,
                  Icons.numbers,
                  'Plat Nomor',
                  plateNumber.toUpperCase(),
                  AppConstants.accentColor,
                ),
                const SizedBox(height: 16),

                // Color
                _buildInfoRowWithColor(
                  context,
                  'Warna Kendaraan',
                  color,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(
    BuildContext context,
    IconData icon,
    String label,
    String value,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.paddingMedium),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: 22,
              color: color,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppConstants.textSecondary,
                        fontSize: 12,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRowWithColor(
    BuildContext context,
    String label,
    String colorName,
  ) {
    // Map color names to actual colors for display
    Color displayColor = _getColorFromName(colorName);

    return Container(
      padding: const EdgeInsets.all(AppConstants.paddingMedium),
      decoration: BoxDecoration(
        color: displayColor.withOpacity(0.05),
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
        border: Border.all(
          color: displayColor.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: displayColor.withOpacity(0.3),
              shape: BoxShape.circle,
              border: Border.all(
                color: displayColor,
                width: 2,
              ),
            ),
            child: Center(
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: displayColor,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppConstants.textSecondary,
                        fontSize: 12,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  colorName,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getColorFromName(String colorName) {
    final name = colorName.toLowerCase();
    if (name.contains('merah') || name.contains('red')) return Colors.red;
    if (name.contains('biru') || name.contains('blue')) return Colors.blue;
    if (name.contains('hitam') || name.contains('black')) return Colors.grey[900]!;
    if (name.contains('putih') || name.contains('white')) return Colors.grey[400]!;
    if (name.contains('kuning') || name.contains('yellow')) return Colors.amber;
    if (name.contains('hijau') || name.contains('green')) return Colors.green;
    if (name.contains('abu') || name.contains('grey')) return Colors.grey;
    if (name.contains('silver')) return Colors.grey[300]!;
    if (name.contains('coklat') || name.contains('brown')) return Colors.brown;
    if (name.contains('orange')) return Colors.orange;
    return AppConstants.primaryColor; // default
  }
}

