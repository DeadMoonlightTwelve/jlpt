class NotificationService {
  static const String defaultTime = '20:00';
  static const bool defaultEnabled = true;

  static ({int hour, int minute}) parseTimeOfDay(String time) {
    final parts = time.split(':');
    if (parts.length != 2) {
      throw FormatException('Invalid time format: $time');
    }
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) {
      throw FormatException('Invalid time format: $time');
    }
    return (hour: hour, minute: minute);
  }

  static String formatTimeOfDay({required int hour, required int minute}) {
    return '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
  }

  static String encodeTimesList(List<String> times) => times.join(',');

  static List<String> decodeTimesList(String encoded) {
    if (encoded.isEmpty) return [];
    return encoded.split(',');
  }

  // Platform-specific notification scheduling will be integrated
  // with flutter_local_notifications in Phase 7 (polish).
  // For now, this service handles time parsing/formatting and defaults.
}
