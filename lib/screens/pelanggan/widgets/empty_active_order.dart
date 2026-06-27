import 'package:flutter/material.dart';

/// Widget untuk menampilkan state ketika tidak ada pesanan aktif
class EmptyActiveOrder extends StatelessWidget {
  final VoidCallback? onOrderNow;

  const EmptyActiveOrder({
    super.key,
    this.onOrderNow,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icon
            Icon(
              Icons.inbox,
              size: 80,
              color: Colors.grey[300],
            ),

            const SizedBox(height: 16),

            // Title
            Text(
              'Tidak Ada Pesanan Aktif',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[600],
                  ),
            ),

            const SizedBox(height: 8),

            // Subtitle
            Text(
              'Mulai pesan layanan sekarang',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey[500],
                  ),
            ),

            const SizedBox(height: 24),

            // Button
            if (onOrderNow != null)
              ElevatedButton.icon(
                onPressed: onOrderNow,
                icon: const Icon(Icons.add),
                label: const Text('Pesan Sekarang'),
              ),
          ],
        ),
      ),
    );
  }
}

