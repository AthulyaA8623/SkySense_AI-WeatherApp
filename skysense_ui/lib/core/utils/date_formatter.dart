import 'package:intl/intl.dart';

/// Date and time formatting utilities for the weather app
class DateFormatter {
  DateFormatter._();

  /// Formats a date string like "2024-05-17" to "Fri, 17 May 2024"
  static String formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('EEE, d MMM yyyy').format(date);
    } catch (_) {
      return dateStr;
    }
  }

  /// Formats an epoch timestamp to a time string like "6:02 AM"
  static String formatEpochToTime(int epoch) {
    final dt = DateTime.fromMillisecondsSinceEpoch(epoch * 1000);
    return DateFormat('h:mm a').format(dt);
  }

  /// Formats an API time string "2024-05-17 11:00" to "11 AM"
  static String formatHour(String timeStr) {
    try {
      final dt = DateFormat('yyyy-MM-dd HH:mm').parse(timeStr);
      return DateFormat('h a').format(dt);
    } catch (_) {
      return timeStr;
    }
  }

  /// Formats an API date string "2024-05-17" to "Sat, 18 May"
  static String formatDayShort(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('EEE, d MMM').format(date);
    } catch (_) {
      return dateStr;
    }
  }

  /// Returns "Now" if the hour matches current time, otherwise formatted hour
  static String formatHourOrNow(String timeStr) {
    try {
      final dt = DateFormat('yyyy-MM-dd HH:mm').parse(timeStr);
      final now = DateTime.now();
      if (dt.hour == now.hour && dt.day == now.day) {
        return 'Now';
      }
      return DateFormat('h a').format(dt);
    } catch (_) {
      return timeStr;
    }
  }

  /// Checks if a forecast hour is in the future (or current hour)
  static bool isCurrentOrFuture(String timeStr) {
    try {
      final dt = DateFormat('yyyy-MM-dd HH:mm').parse(timeStr);
      final now = DateTime.now();
      return dt.isAfter(now.subtract(const Duration(hours: 1)));
    } catch (_) {
      return true;
    }
  }
}
