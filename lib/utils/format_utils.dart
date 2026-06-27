import 'package:intl/intl.dart';

class CurrencyUtils {
  static final _currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  /// Format harga ke format Rupiah
  /// Contoh: 100000 -> Rp 100.000
  static String formatCurrency(double amount) {
    return _currencyFormat.format(amount);
  }

  /// Format harga tanpa prefix Rp
  /// Contoh: 100000 -> 100.000
  static String formatCurrencyNoSymbol(double amount) {
    final formatted = _currencyFormat.format(amount);
    return formatted.replaceAll('Rp ', '').trim();
  }

  /// Parse currency string menjadi double
  /// Contoh: "Rp 100.000" -> 100000.0
  static double parseCurrency(String value) {
    return _currencyFormat.parse(value).toDouble();
  }
}

class DateTimeUtils {
  /// Format tanggal ke format lokal Indonesia
  /// Contoh: 2024-05-18 -> 18 Mei 2024
  static String formatDateIndonesian(DateTime date) {
    return DateFormat('dd MMMM yyyy', 'id_ID').format(date);
  }

  /// Format waktu ke format HH:mm
  /// Contoh: 14:30
  static String formatTime(DateTime date) {
    return DateFormat('HH:mm').format(date);
  }

  /// Format datetime lengkap
  /// Contoh: 18 Mei 2024, 14:30
  static String formatDateTimeIndonesian(DateTime date) {
    return DateFormat('dd MMMM yyyy, HH:mm', 'id_ID').format(date);
  }

  /// Format waktu relatif
  /// Contoh: "2 jam yang lalu", "Kemarin", "Minggu lalu"
  static String formatTimeAgo(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inSeconds < 60) {
      return 'Baru saja';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes} menit yang lalu';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} jam yang lalu';
    } else if (difference.inDays == 1) {
      return 'Kemarin';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} hari yang lalu';
    } else if (difference.inDays < 30) {
      final weeks = (difference.inDays / 7).floor();
      return '$weeks minggu yang lalu';
    } else if (difference.inDays < 365) {
      final months = (difference.inDays / 30).floor();
      return '$months bulan yang lalu';
    } else {
      final years = (difference.inDays / 365).floor();
      return '$years tahun yang lalu';
    }
  }
}

class VehicleUtils {
  static String getVehicleIcon(String vehicleType) {
    switch (vehicleType.toLowerCase()) {
      case 'motor':
      case 'motorcycle':
        return '🏍️';
      case 'mobil':
      case 'car':
        return '🚗';
      case 'suv':
        return '🚙';
      case 'truck':
      case 'truk':
        return '🚚';
      default:
        return '🚗';
    }
  }

  static String getVehicleLabel(String vehicleType) {
    switch (vehicleType.toLowerCase()) {
      case 'motor':
      case 'motorcycle':
        return 'Motor';
      case 'mobil':
      case 'car':
        return 'Mobil';
      case 'suv':
        return 'SUV';
      case 'truck':
      case 'truk':
        return 'Truk';
      default:
        return 'Kendaraan';
    }
  }
}
