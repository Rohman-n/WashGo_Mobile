import 'dart:async';
import 'package:flutter/material.dart';

class IncomingOrderModal extends StatefulWidget {
  final String customerName;
  final String servicePackage;
  final String estimatedDistance;
  final double estimatedDuration;
  final String customerLocation;
  final String phoneNumber;
  final double price;
  final String orderTime;
  final String? notes;
  final VoidCallback onAccept;
  final VoidCallback onReject;

  const IncomingOrderModal({
    super.key,
    required this.customerName,
    required this.servicePackage,
    required this.estimatedDistance,
    required this.estimatedDuration,
    required this.customerLocation,
    required this.phoneNumber,
    required this.price,
    required this.orderTime,
    this.notes,
    required this.onAccept,
    required this.onReject,
  });

  @override
  State<IncomingOrderModal> createState() => _IncomingOrderModalState();
}

class _IncomingOrderModalState extends State<IncomingOrderModal> {
  late int _remainingSeconds;
  late Timer _timer;
  bool _isTimeExpired = false;

  @override
  void initState() {
    super.initState();
    _remainingSeconds = 60;
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _remainingSeconds--;
        if (_remainingSeconds <= 0) {
          _isTimeExpired = true;
          _timer.cancel();
          _handleTimeExpired();
        }
      });
    });
  }

  void _handleTimeExpired() {
    widget.onReject();
    if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final primaryDark = const Color(0xFF0B214D);
    final bgLightBlue = const Color(0xFFF0F4F8); // Latar kotak info
    final borderColor = const Color(0xFFE2E8F0);
    final greenButton = const Color(0xFF0D9488); // Teal-green
    final rejectButtonBg = const Color(0xFFDBEAFE);
    final rejectButtonText = const Color(0xFF1E3A8A);

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      backgroundColor: Colors.transparent,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header Biru Gelap
            Container(
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
              decoration: BoxDecoration(
                color: primaryDark,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
              ),
              child: Column(
                children: [
                  const Text(
                    'Pesanan Baru!',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tinjau rincian sebelum menerima',
                    style: TextStyle(
                      color: Colors.grey[300],
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),

            // Konten
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // Box Pelanggan
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: bgLightBlue,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: borderColor),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'PELANGGAN',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey[600],
                                letterSpacing: 1.0,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              widget.customerName,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: primaryDark,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Box Detail Pesanan
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: bgLightBlue,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: borderColor),
                    ),
                    child: Column(
                      children: [
                        // Paket Layanan
                        _buildDetailRow(
                          icon: Icons.local_car_wash,
                          label: 'PAKET LAYANAN',
                          value: widget.servicePackage,
                          primaryDark: primaryDark,
                          borderColor: borderColor,
                        ),
                        const SizedBox(height: 16),
                        
                        // Kendaraan
                        _buildDetailRow(
                          icon: Icons.directions_car,
                          label: 'KENDARAAN',
                          value: 'Honda CR-V Hitam (B 2024 VXX)', // dummy matching UI
                          primaryDark: primaryDark,
                          borderColor: borderColor,
                        ),
                        const SizedBox(height: 16),
                        
                        // Lokasi & Jarak
                        _buildDetailRow(
                          icon: Icons.navigation,
                          label: 'LOKASI & JARAK',
                          value: widget.customerLocation,
                          primaryDark: primaryDark,
                          borderColor: borderColor,
                          trailingText: widget.estimatedDistance,
                          trailingColor: greenButton,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Tombol Konfirmasi
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _isTimeExpired
                          ? null
                          : () {
                              _timer.cancel();
                              widget.onAccept();
                              Navigator.pop(context);
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: greenButton,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 0,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Icon(Icons.check_circle, color: Colors.white, size: 20),
                          SizedBox(width: 8),
                          Text(
                            'Konfirmasi Pesanan',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
    required Color primaryDark,
    required Color borderColor,
    String? trailingText,
    Color? trailingColor,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFFE2E8F0),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: primaryDark, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[600],
                  letterSpacing: 1.0,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      value,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: primaryDark,
                      ),
                    ),
                  ),
                  if (trailingText != null) ...[
                    const SizedBox(width: 8),
                    Text(
                      trailingText.replaceAll(' ', '\n'), // format like "2.4\nkm"
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: trailingColor,
                      ),
                    ),
                  ]
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
