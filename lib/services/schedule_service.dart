import 'package:dio/dio.dart';
import '../models/schedule_order_model.dart';
import '../config/api_config.dart';
import 'dio_client.dart';
class ScheduleService {
  static final DioClient _dio = DioClient();

  /// Get available time slots for a specific date
  static Future<({
    bool success,
    List<TimeSlot> slots,
    String message,
  })> getAvailableSlots(DateTime date) async {
    try {
      final dateStr = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      
      final response = await _dio.get(
        '${ApiConfig.baseUrl}${ApiConfig.availableSchedules}',
        queryParameters: {'date': dateStr},
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data is String) throw Exception("Server returns plain text");
        final List<dynamic> slotsData = data is List ? data : (data is Map ? (data['data'] ?? []) : []);
        final slots = slotsData
            .map((slot) => TimeSlot.fromJson(slot as Map<String, dynamic>))
            .toList();

        return (
          success: true,
          slots: slots,
          message: 'Berhasil mengambil slot waktu',
        );
      }

      return (
        success: false,
        slots: <TimeSlot>[],
        message: 'Gagal mengambil slot waktu',
      );
    } catch (e) {
      return (
        success: false,
        slots: <TimeSlot>[],
        message: e.toString(),
      );
    }
  }

  /// Get available dates (next 7 days from today)
  static List<DateTime> getAvailableDates() {
    final now = DateTime.now();
    final dates = <DateTime>[];
    
    for (int i = 0; i < 7; i++) {
      dates.add(DateTime(now.year, now.month, now.day + i));
    }
    
    return dates;
  }

  /// Format time slot for display
  static String formatTimeSlot(String timeSlot) {
    return timeSlot; // Already in format "08:00 - 09:00"
  }
}
