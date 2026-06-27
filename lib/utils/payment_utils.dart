import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

class ClipboardUtils {
  /// Copy teks ke clipboard
  static Future<void> copyToClipboard(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
  }

  /// Copy dan tampilkan snackbar
  static Future<void> copyWithFeedback(
    String text, {
    required Function(String) onCopy,
  }) async {
    await copyToClipboard(text);
    onCopy(text);
  }
}

class DeepLinkUtils {
  /// Launch GoPay app dengan nomor tujuan
  static Future<void> launchGoPay(String phoneNumber) async {
    final url = 'gojek://payment?phone=$phoneNumber';
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    } else {
      // Fallback ke GoPay di app store jika app tidak terinstall
      await launchUrl(
        Uri.parse(
          'https://play.google.com/store/apps/details?id=com.gojek.app',
        ),
      );
    }
  }

  /// Launch OVO app dengan nomor tujuan
  static Future<void> launchOVO(String phoneNumber) async {
    final url = 'ovo://transfer?phone=$phoneNumber';
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    } else {
      // Fallback ke OVO di app store
      await launchUrl(
        Uri.parse(
          'https://play.google.com/store/apps/details?id=com.ovo.app',
        ),
      );
    }
  }

  /// Open payment app secara generik
  static Future<void> launchPaymentApp(String method, String phoneNumber) async {
    switch (method.toLowerCase()) {
      case 'gopay':
        await launchGoPay(phoneNumber);
        break;
      case 'ovo':
        await launchOVO(phoneNumber);
        break;
    }
  }
}

class PaymentUtils {
  /// Format nominal dengan unique code (untuk bank transfer)
  /// Contoh: amount=100000, uniqueCode="123" → "100.123"
  static String formatAmountWithUniqueCode(double amount, String? uniqueCode) {
    if (uniqueCode == null || uniqueCode.isEmpty) {
      return _formatCurrency(amount);
    }
    final totalAmount = amount + int.parse(uniqueCode);
    return _formatCurrency(totalAmount);
  }

  /// Format currency standard (dari format_utils.dart)
  static String _formatCurrency(double amount) {
    return amount
        .toStringAsFixed(0)
        .replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (match) => '${match[1]}.');
  }

  /// Parse nominal dengan unique code
  /// Input: "100.123" → output: { amount: 100000, uniqueCode: "123" }
  static ({double amount, String uniqueCode}) parseAmountWithUniqueCode(
    double baseAmount,
    String? uniqueCode,
  ) {
    return (
      amount: baseAmount,
      uniqueCode: uniqueCode ?? '',
    );
  }

  /// Generate unique code (3 digit random)
  static String generateUniqueCode() {
    return (DateTime.now().millisecond % 1000).toString().padLeft(3, '0');
  }

  /// Check apakah nominal valid dengan unique code
  static bool isValidAmountWithUniqueCode(
    double totalAmount,
    double baseAmount,
    String? uniqueCode,
  ) {
    if (uniqueCode == null || uniqueCode.isEmpty) {
      return totalAmount == baseAmount;
    }
    final expected = baseAmount + int.parse(uniqueCode);
    return totalAmount == expected;
  }
}

class QRCodeUtils {
  /// Get sisa waktu dalam format readable
  static String formatRemainingTime(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  /// Check apakah waktu hampir habis (< 2 menit = 120 detik)
  static bool isAlmostExpired(int seconds) {
    return seconds < 120;
  }

  /// Get warna berdasarkan sisa waktu
  /// Hijau > 5 menit, Kuning 2-5 menit, Merah < 2 menit
  static ({String color, String status}) getStatusFromTime(int seconds) {
    if (seconds < 0) {
      return (color: 'red', status: 'Expired');
    } else if (seconds < 120) {
      return (color: 'red', status: 'Segera Habis');
    } else if (seconds < 300) {
      return (color: 'orange', status: 'Hampir Habis');
    } else {
      return (color: 'green', status: 'Valid');
    }
  }
}
