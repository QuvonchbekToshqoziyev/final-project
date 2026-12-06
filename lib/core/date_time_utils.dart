import 'package:intl/intl.dart';

/// Date and 5-minute time slot utilities shared across screens and state providers.
class DateTimeUtils {
  DateTimeUtils._();

  static String formatIsoDate(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  static String friendlyDate(String isoDate) {
    final parsed = DateTime.tryParse(isoDate);
    if (parsed == null) return isoDate;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(parsed.year, parsed.month, parsed.day);
    final diff = target.difference(today).inDays;

    if (diff == 0) return 'Today · ${DateFormat('EEE d MMM').format(parsed)}';
    if (diff == 1) return 'Tomorrow · ${DateFormat('EEE d MMM').format(parsed)}';
    return DateFormat('EEE d MMM').format(parsed);
  }

  /// Parses "HH:MM" into total minutes since midnight.
  static int toMinutes(String hhmm) {
    final parts = hhmm.split(':');
    if (parts.length != 2) return 0;
    final h = int.tryParse(parts[0]) ?? 0;
    final m = int.tryParse(parts[1]) ?? 0;
    return h * 60 + m;
  }

  /// Formats total minutes since midnight as "HH:MM".
  static String fromMinutes(int totalMinutes) {
    final h = (totalMinutes ~/ 60).toString().padLeft(2, '0');
    final m = (totalMinutes % 60).toString().padLeft(2, '0');
    return '$h:$m';
  }

  /// Generates consecutive 5-minute slot time pairs inside a [startHour, endHour) block.
  static List<(String start, String end)> generateFiveMinuteWindows({
    required int startHour,
    required int durationBlocks,
  }) {
    final windows = <(String, String)>[];
    final baseMinutes = startHour * 60;
    for (var i = 0; i < durationBlocks; i++) {
      final s = baseMinutes + i * 5;
      windows.add((fromMinutes(s), fromMinutes(s + 5)));
    }
    return windows;
  }
}
