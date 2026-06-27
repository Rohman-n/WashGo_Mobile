import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../models/payment.dart';
import '../../../providers/payment_provider.dart';
import '../../../utils/app_constants.dart';
import '../../../utils/payment_utils.dart';

/// Widget untuk metode QRIS
class QRISPaymentWidget extends StatefulWidget {
  final PaymentResponse payment;
  final VoidCallback onRefresh;
  final bool isRefreshing;

  const QRISPaymentWidget({
    super.key,
    required this.payment,
    required this.onRefresh,
    required this.isRefreshing,
  });

  @override
  State<QRISPaymentWidget> createState() => _QRISPaymentWidgetState();
}

class _QRISPaymentWidgetState extends State<QRISPaymentWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);

    _animation = Tween(begin: 1.0, end: 1.05).animate(_animationController);
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<PaymentProvider>(context);
    final remainingSeconds = provider.getQRRemainingSeconds();
    final isExpired = remainingSeconds <= 0;
    final isAlmostExpired = remainingSeconds < 120 && remainingSeconds > 0;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Instruksi
          Padding(
            padding: const EdgeInsets.all(AppConstants.paddingMedium),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Scan QR Code',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppConstants.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Buka aplikasi e-wallet Anda dan scan QR code di bawah ini',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppConstants.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          // QR Code Image
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.paddingMedium,
              vertical: AppConstants.paddingSmall,
            ),
            child: Center(
              child: ScaleTransition(
                scale: _animation,
                child: Container(
                  padding: const EdgeInsets.all(AppConstants.paddingMedium),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(
                      AppConstants.borderRadiusMedium,
                    ),
                    border: Border.all(
                      color: AppConstants.borderColor,
                      width: 2,
                    ),
                  ),
                  child: widget.payment.qrCodeUrl != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            widget.payment.qrCodeUrl!,
                            width: 280,
                            height: 280,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                width: 280,
                                height: 280,
                                color: AppConstants.greyLight,
                                child: const Center(
                                  child: Icon(
                                    Icons.qr_code,
                                    size: 64,
                                    color: AppConstants.greyMedium,
                                  ),
                                ),
                              );
                            },
                          ),
                        )
                      : Container(
                          width: 280,
                          height: 280,
                          color: AppConstants.greyLight,
                          child: const Center(
                            child: Icon(
                              Icons.qr_code,
                              size: 64,
                              color: AppConstants.greyMedium,
                            ),
                          ),
                        ),
                ),
              ),
            ),
          ),
          // Timer
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.paddingMedium,
              vertical: AppConstants.paddingMedium,
            ),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppConstants.paddingMedium),
              decoration: BoxDecoration(
                color: isExpired
                    ? AppConstants.errorColor.withOpacity(0.1)
                    : isAlmostExpired
                        ? AppConstants.warningColor.withOpacity(0.1)
                        : AppConstants.successColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isExpired
                      ? AppConstants.errorColor
                      : isAlmostExpired
                          ? AppConstants.warningColor
                          : AppConstants.successColor,
                  width: 1.5,
                ),
              ),
              child: Column(
                children: [
                  const Text(
                    'Waktu Berlaku',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppConstants.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    provider.getQRRemainingTime(),
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: isExpired
                          ? AppConstants.errorColor
                          : isAlmostExpired
                              ? AppConstants.warningColor
                              : AppConstants.successColor,
                    ),
                  ),
                  if (isAlmostExpired)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        isExpired ? 'QR Code Expired' : 'Segera Habis',
                        style: TextStyle(
                          fontSize: 12,
                          color: isExpired
                              ? AppConstants.errorColor
                              : AppConstants.warningColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          // Refresh Button
          if (isExpired)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppConstants.paddingMedium,
              ),
              child: SizedBox(
                width: double.infinity,
                height: AppConstants.buttonHeightMedium,
                child: ElevatedButton(
                  onPressed: widget.isRefreshing ? null : widget.onRefresh,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppConstants.primaryColor,
                    disabledBackgroundColor: AppConstants.greyMedium,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: widget.isRefreshing
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          'Refresh QR Code',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Widget untuk metode GoPay/OVO
class EWalletPaymentWidget extends StatelessWidget {
  final PaymentResponse payment;
  final bool isGoPay;
  final VoidCallback onLaunchApp;

  const EWalletPaymentWidget({
    super.key,
    required this.payment,
    required this.isGoPay,
    required this.onLaunchApp,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.paddingMedium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Instruksi
            const Text(
              'Langkah-Langkah Pembayaran',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppConstants.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            // Steps
            if (payment.steps != null && payment.steps!.isNotEmpty)
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: payment.steps!.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: AppConstants.primaryColor,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              '${index + 1}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              payment.steps![index],
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppConstants.textPrimary,
                                height: 1.5,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            const SizedBox(height: 24),
            // Nomor tujuan
            if (payment.phoneNumber != null)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Nomor Tujuan',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppConstants.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppConstants.paddingMedium,
                      vertical: AppConstants.paddingSmall,
                    ),
                    decoration: BoxDecoration(
                      color: AppConstants.greyLight,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: AppConstants.borderColor,
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            payment.phoneNumber!,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppConstants.textPrimary,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            ClipboardUtils.copyToClipboard(
                              payment.phoneNumber!,
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Nomor tujuan disalin'),
                                duration: Duration(seconds: 2),
                              ),
                            );
                          },
                          icon: const Icon(Icons.copy),
                          iconSize: 18,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 24),
            // Buka App Button
            SizedBox(
              width: double.infinity,
              height: AppConstants.buttonHeightMedium,
              child: ElevatedButton.icon(
                onPressed: onLaunchApp,
                icon: Icon(
                  isGoPay ? Icons.smartphone : Icons.wallet_outlined,
                ),
                label: Text(
                  'Buka ${isGoPay ? 'GoPay' : 'OVO'}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppConstants.primaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Widget untuk metode Transfer Bank
class BankTransferPaymentWidget extends StatelessWidget {
  final BankInfo bankInfo;

  const BankTransferPaymentWidget({
    super.key,
    required this.bankInfo,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.paddingMedium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Instruksi
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppConstants.paddingMedium),
              decoration: BoxDecoration(
                color: AppConstants.primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppConstants.primaryColor,
                  width: 1,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '⚠️ Perhatian',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppConstants.primaryColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Transfer ke rekening di bawah dengan nominal PERSIS seperti yang ditampilkan (termasuk 3 digit kode unik). Pembayaran akan otomatis terverifikasi setelah transfer.',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppConstants.textSecondary,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Detail Bank
            _buildBankDetailSection(
              context,
              'Nama Bank',
              bankInfo.bankName,
            ),
            const SizedBox(height: 16),
            _buildBankDetailSection(
              context,
              'Nomor Rekening',
              bankInfo.accountNumber,
              isCopyable: true,
            ),
            const SizedBox(height: 16),
            _buildBankDetailSection(
              context,
              'Atas Nama',
              bankInfo.accountHolder,
            ),
            const SizedBox(height: 24),
            // Nominal
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Nominal Transfer',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppConstants.textSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppConstants.paddingMedium),
                  decoration: BoxDecoration(
                    color: AppConstants.successColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: AppConstants.successColor,
                      width: 2,
                    ),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'TOTAL YANG HARUS DITRANSFER',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppConstants.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Rp ${bankInfo.getTotalAmount().toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (match) => '${match[1]}.')}',
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          color: AppConstants.successColor,
                        ),
                      ),
                      if (bankInfo.uniqueCode != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            'Rp ${bankInfo.amount.toStringAsFixed(0)} + ${bankInfo.uniqueCode} (kode unik)',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppConstants.textSecondary,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            // Copy Nomor Rekening Button
            SizedBox(
              width: double.infinity,
              height: AppConstants.buttonHeightMedium,
              child: OutlinedButton.icon(
                onPressed: () {
                  ClipboardUtils.copyToClipboard(bankInfo.accountNumber);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Nomor rekening disalin'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                },
                icon: const Icon(Icons.copy),
                label: const Text('Salin Nomor Rekening'),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(
                    color: AppConstants.primaryColor,
                    width: 2,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBankDetailSection(
    BuildContext context,
    String label,
    String value, {
    bool isCopyable = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppConstants.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: isCopyable
              ? () {
                  ClipboardUtils.copyToClipboard(value);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('$label disalin'),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                }
              : null,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.paddingMedium,
              vertical: AppConstants.paddingSmall,
            ),
            decoration: BoxDecoration(
              color: AppConstants.greyLight,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AppConstants.borderColor,
                width: 1,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    value,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppConstants.textPrimary,
                    ),
                  ),
                ),
                if (isCopyable)
                  const Icon(
                    Icons.copy,
                    size: 18,
                    color: AppConstants.textSecondary,
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

