/// Local reminder for an upcoming office-hour booking or weekly slot.
class SlotReminder {
  const SlotReminder({
    required this.id,
    required this.bookingId,
    required this.title,
    required this.instructorName,
    required this.date,
    required this.time,
    required this.minutesBefore,
    required this.isEnabled,
    required this.note,
  });

  final String id;
  final String? bookingId;
  final String title;
  final String instructorName;
  final String date;
  final String time;
  final int minutesBefore;
  final bool isEnabled;
  final String note;

  SlotReminder copyWith({bool? isEnabled, int? minutesBefore, String? note}) {
    return SlotReminder(
      id: id,
      bookingId: bookingId,
      title: title,
      instructorName: instructorName,
      date: date,
      time: time,
      minutesBefore: minutesBefore ?? this.minutesBefore,
      isEnabled: isEnabled ?? this.isEnabled,
      note: note ?? this.note,
    );
  }

  factory SlotReminder.fromJson(Map<String, dynamic> json) {
    final enabledRaw = json['is_enabled'];
    final enabled = enabledRaw is bool ? enabledRaw : (enabledRaw as num?) == 1;
    return SlotReminder(
      id: json['id'] as String,
      bookingId: json['booking_id'] as String?,
      title: json['title'] as String,
      instructorName: json['instructor_name'] as String,
      date: json['date'] as String,
      time: json['time'] as String,
      minutesBefore: (json['minutes_before'] as num?)?.toInt() ?? 10,
      isEnabled: enabled,
      note: json['note'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'booking_id': bookingId,
        'title': title,
        'instructor_name': instructorName,
        'date': date,
        'time': time,
        'minutes_before': minutesBefore,
        'is_enabled': isEnabled ? 1 : 0,
        'note': note,
      };
}
