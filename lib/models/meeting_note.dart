/// Student meeting notes and action items linked to a booking.
class MeetingNote {
  const MeetingNote({
    required this.id,
    required this.bookingId,
    required this.content,
    required this.actionItems,
    required this.updatedAt,
  });

  final String id;
  final String bookingId;
  final String content;
  final String actionItems;
  final String updatedAt;

  factory MeetingNote.fromJson(Map<String, dynamic> json) {
    return MeetingNote(
      id: json['id'] as String,
      bookingId: json['booking_id'] as String,
      content: json['content'] as String? ?? '',
      actionItems: json['action_items'] as String? ?? '',
      updatedAt: json['updated_at'] as String? ?? DateTime.now().toIso8601String(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'booking_id': bookingId,
        'content': content,
        'action_items': actionItems,
        'updated_at': updatedAt,
      };
}
