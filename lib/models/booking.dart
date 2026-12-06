import 'dart:convert';

enum BookingStatus {
  confirmed('confirmed', 'Confirmed'),
  checkedIn('checked_in', 'Checked In'),
  completed('completed', 'Completed'),
  cancelled('cancelled', 'Cancelled');

  const BookingStatus(this.value, this.label);
  final String value;
  final String label;

  static BookingStatus fromValue(String raw) {
    return BookingStatus.values.firstWhere(
      (s) => s.value == raw,
      orElse: () => BookingStatus.confirmed,
    );
  }
}

/// Represents a student's office-hour reservation spanning one or more 5-minute slots.
class Booking {
  const Booking({
    required this.id,
    required this.instructorId,
    required this.instructorName,
    required this.room,
    required this.slotIds,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.durationMinutes,
    required this.topicCategory,
    required this.reason,
    required this.prepNotes,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final String instructorId;
  final String instructorName;
  final String room;
  final List<String> slotIds;
  final String date;
  final String startTime;
  final String endTime;
  final int durationMinutes;
  final String topicCategory;
  final String reason;
  final String prepNotes;
  final BookingStatus status;
  final String createdAt;

  String get timeRange => '$startTime–$endTime';
  int get slotCount => slotIds.isEmpty ? (durationMinutes ~/ 5).clamp(1, 12) : slotIds.length;

  Booking copyWith({
    List<String>? slotIds,
    String? date,
    String? startTime,
    String? endTime,
    int? durationMinutes,
    String? prepNotes,
    BookingStatus? status,
  }) {
    return Booking(
      id: id,
      instructorId: instructorId,
      instructorName: instructorName,
      room: room,
      slotIds: slotIds ?? this.slotIds,
      date: date ?? this.date,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      topicCategory: topicCategory,
      reason: reason,
      prepNotes: prepNotes ?? this.prepNotes,
      status: status ?? this.status,
      createdAt: createdAt,
    );
  }

  factory Booking.fromJson(Map<String, dynamic> json) {
    final rawSlots = json['slot_ids'];
    final List<String> slotsList;
    if (rawSlots is List) {
      slotsList = rawSlots.cast<String>();
    } else if (json['slot_ids_json'] is String) {
      slotsList = (jsonDecode(json['slot_ids_json'] as String) as List).cast<String>();
    } else {
      slotsList = const [];
    }

    return Booking(
      id: json['id'] as String,
      instructorId: json['instructor_id'] as String,
      instructorName: json['instructor_name'] as String,
      room: json['room'] as String,
      slotIds: slotsList,
      date: json['date'] as String,
      startTime: json['start_time'] as String,
      endTime: json['end_time'] as String,
      durationMinutes: (json['duration_minutes'] as num).toInt(),
      topicCategory: json['topic_category'] as String? ?? 'General',
      reason: json['reason'] as String,
      prepNotes: json['prep_notes'] as String? ?? '',
      status: BookingStatus.fromValue(json['status'] as String? ?? 'confirmed'),
      createdAt: json['created_at'] as String? ?? DateTime.now().toIso8601String(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'instructor_id': instructorId,
        'instructor_name': instructorName,
        'room': room,
        'slot_ids': slotIds,
        'date': date,
        'start_time': startTime,
        'end_time': endTime,
        'duration_minutes': durationMinutes,
        'topic_category': topicCategory,
        'reason': reason,
        'prep_notes': prepNotes,
        'status': status.value,
        'created_at': createdAt,
      };
}
