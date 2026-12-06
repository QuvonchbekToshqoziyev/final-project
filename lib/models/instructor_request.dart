enum RequestStatus {
  pending('pending', 'Pending'),
  accepted('accepted', 'Accepted'),
  declined('declined', 'Declined');

  const RequestStatus(this.value, this.label);
  final String value;
  final String label;

  static RequestStatus fromValue(String raw) {
    return RequestStatus.values.firstWhere(
      (s) => s.value == raw,
      orElse: () => RequestStatus.pending,
    );
  }
}

/// Custom office-hour time request sent by a student when listed 5-minute slots don't fit.
class InstructorRequest {
  const InstructorRequest({
    required this.id,
    required this.instructorId,
    required this.instructorName,
    required this.preferredDate,
    required this.preferredTime,
    required this.durationMinutes,
    required this.reason,
    required this.status,
    required this.instructorReply,
    required this.createdAt,
  });

  final String id;
  final String instructorId;
  final String instructorName;
  final String preferredDate;
  final String preferredTime;
  final int durationMinutes;
  final String reason;
  final RequestStatus status;
  final String instructorReply;
  final String createdAt;

  InstructorRequest copyWith({
    RequestStatus? status,
    String? instructorReply,
  }) {
    return InstructorRequest(
      id: id,
      instructorId: instructorId,
      instructorName: instructorName,
      preferredDate: preferredDate,
      preferredTime: preferredTime,
      durationMinutes: durationMinutes,
      reason: reason,
      status: status ?? this.status,
      instructorReply: instructorReply ?? this.instructorReply,
      createdAt: createdAt,
    );
  }

  factory InstructorRequest.fromJson(Map<String, dynamic> json) {
    return InstructorRequest(
      id: json['id'] as String,
      instructorId: json['instructor_id'] as String,
      instructorName: json['instructor_name'] as String,
      preferredDate: json['preferred_date'] as String,
      preferredTime: json['preferred_time'] as String,
      durationMinutes: (json['duration_minutes'] as num?)?.toInt() ?? 5,
      reason: json['reason'] as String,
      status: RequestStatus.fromValue(json['status'] as String? ?? 'pending'),
      instructorReply: json['instructor_reply'] as String? ?? '',
      createdAt: json['created_at'] as String? ?? DateTime.now().toIso8601String(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'instructor_id': instructorId,
        'instructor_name': instructorName,
        'preferred_date': preferredDate,
        'preferred_time': preferredTime,
        'duration_minutes': durationMinutes,
        'reason': reason,
        'status': status.value,
        'instructor_reply': instructorReply,
        'created_at': createdAt,
      };
}
