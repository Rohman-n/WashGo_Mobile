class CurrencyFormatter {
  /// Format nilai ke format currency Rupiah
  /// Example: 150000 -> "Rp150.000"
  static String formatCurrency(double value) {
    final parts = value.toStringAsFixed(0).split('');
    String result = '';
    int count = 0;
    
    for (int i = parts.length - 1; i >= 0; i--) {
      if (count > 0 && count % 3 == 0) {
        result = '.$result';
      }
      result = parts[i] + result;
      count++;
    }
    
    return 'Rp$result';
  }

  /// Format nilai ke format currency tanpa prefix
  /// Example: 150000 -> "150.000"
  static String formatNumber(double value) {
    final parts = value.toStringAsFixed(0).split('');
    String result = '';
    int count = 0;
    
    for (int i = parts.length - 1; i >= 0; i--) {
      if (count > 0 && count % 3 == 0) {
        result = '.$result';
      }
      result = parts[i] + result;
      count++;
    }
    
    return result;
  }

  /// Parse string ke double
  /// Example: "Rp150.000" -> 150000.0
  static double parseCurrency(String value) {
    String cleaned = value.replaceAll('Rp', '').replaceAll('.', '');
    return double.tryParse(cleaned) ?? 0.0;
  }
}

class TimeFormatter {
  /// Format DateTime ke jam dengan format HH:mm
  static String formatTime(DateTime dateTime) {
    return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  /// Format DateTime ke tanggal dengan format dd MMM yyyy
  static String formatDate(DateTime dateTime) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${dateTime.day.toString().padLeft(2, '0')} ${months[dateTime.month - 1]} ${dateTime.year}';
  }

  /// Format DateTime ke tanggal dan jam
  static String formatDateTime(DateTime dateTime) {
    return '${formatDate(dateTime)} ${formatTime(dateTime)}';
  }

  /// Format durasi dalam menit ke string readable
  /// Example: 45 -> "45 menit", 120 -> "2 jam"
  static String formatDuration(double minutes) {
    if (minutes < 60) {
      return '${minutes.toInt()} menit';
    } else {
      final hours = minutes / 60;
      if (hours == hours.toInt()) {
        return '${hours.toInt()} jam';
      } else {
        final h = hours.toInt();
        final m = (minutes % 60).toInt();
        return '$h jam $m menit';
      }
    }
  }

  /// Format countdown timer
  /// Example: 45 -> "0:45", 125 -> "2:05"
  static String formatCountdown(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '$minutes:${secs.toString().padLeft(2, '0')}';
  }

  /// Format DateTime sebagai relative time
  /// Example: 2 hours ago -> "2 jam yang lalu"
  static String formatRelativeTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inSeconds < 60) {
      return 'Baru saja';
    } else if (difference.inMinutes < 60) {
      final minutes = difference.inMinutes;
      return '$minutes menit yang lalu';
    } else if (difference.inHours < 24) {
      final hours = difference.inHours;
      return '$hours jam yang lalu';
    } else if (difference.inDays < 7) {
      final days = difference.inDays;
      return '$days hari yang lalu';
    } else {
      return formatDateTime(dateTime);
    }
  }
}
