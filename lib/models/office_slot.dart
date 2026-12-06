import '../core/date_time_utils.dart';

/// Represents a single 5-minute office-hour slot for an instructor.
class OfficeSlot {
  const OfficeSlot({
    required this.id,
    required this.instructorId,
    required this.date,
    required this.startTime,
    required this.endTime,
    this.durationMinutes = 5,
    this.isBooked = false,
    this.bookingId,
  });

  final String id;
  final String instructorId;
  final String date;
  final String startTime;
  final String endTime;
  final int durationMinutes;
  final bool isBooked;
  final String? bookingId;

  String get timeRange => '$startTime–$endTime';

  OfficeSlot copyWith({
    bool? isBooked,
    String? bookingId,
  }) {
    return OfficeSlot(
      id: id,
      instructorId: instructorId,
      date: date,
      startTime: startTime,
      endTime: endTime,
      durationMinutes: durationMinutes,
      isBooked: isBooked ?? this.isBooked,
      bookingId: bookingId ?? this.bookingId,
    );
  }

  /// Checks whether a list of 5-minute slots forms one contiguous time window.
  static bool areConsecutive(List<OfficeSlot> slots) {
    if (slots.isEmpty) return false;
    if (slots.length == 1) return true;
    final sorted = [...slots]
      ..sort((a, b) => DateTimeUtils.toMinutes(a.startTime).compareTo(DateTimeUtils.toMinutes(b.startTime)));
    for (var i = 0; i < sorted.length - 1; i++) {
      if (sorted[i].date != sorted[i + 1].date) return false;
      if (sorted[i].endTime != sorted[i + 1].startTime) return false;
    }
    return true;
  }

  /// Summarizes one or more consecutive 5-minute slots into start/end/duration.
  static ({String startTime, String endTime, int durationMinutes}) summarizeSelection(
    List<OfficeSlot> slots,
  ) {
    final sorted = [...slots]
      ..sort((a, b) => DateTimeUtils.toMinutes(a.startTime).compareTo(DateTimeUtils.toMinutes(b.startTime)));
    return (
      startTime: sorted.first.startTime,
      endTime: sorted.last.endTime,
      durationMinutes: sorted.fold<int>(0, (sum, s) => sum + s.durationMinutes),
    );
  }

  factory OfficeSlot.fromJson(Map<String, dynamic> json) {
    final bookedRaw = json['is_booked'];
    final booked = bookedRaw is bool ? bookedRaw : (bookedRaw as num?) == 1;
    return OfficeSlot(
      id: json['id'] as String,
      instructorId: json['instructor_id'] as String,
      date: json['date'] as String,
      startTime: json['start_time'] as String,
      endTime: json['end_time'] as String,
      durationMinutes: (json['duration_minutes'] as num?)?.toInt() ?? 5,
      isBooked: booked,
      bookingId: json['booking_id'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'instructor_id': instructorId,
        'date': date,
        'start_time': startTime,
        'end_time': endTime,
        'duration_minutes': durationMinutes,
        'is_booked': isBooked ? 1 : 0,
        'booking_id': bookingId,
      };
}
