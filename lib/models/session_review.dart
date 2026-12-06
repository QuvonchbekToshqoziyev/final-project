/// Student feedback submitted after completing a 5–20 minute office-hour session.
class SessionReview {
  const SessionReview({
    required this.id,
    required this.instructorId,
    required this.bookingId,
    required this.rating,
    required this.comment,
    required this.helpfulTag,
    required this.createdAt,
  });

  final String id;
  final String instructorId;
  final String bookingId;
  final int rating;
  final String comment;
  final String helpfulTag;
  final String createdAt;

  factory SessionReview.fromJson(Map<String, dynamic> json) {
    return SessionReview(
      id: json['id'] as String,
      instructorId: json['instructor_id'] as String,
      bookingId: json['booking_id'] as String,
      rating: (json['rating'] as num).toInt(),
      comment: json['comment'] as String,
      helpfulTag: json['helpful_tag'] as String? ?? 'Helpful',
      createdAt: json['created_at'] as String? ?? DateTime.now().toIso8601String(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'instructor_id': instructorId,
        'booking_id': bookingId,
        'rating': rating,
        'comment': comment,
        'helpful_tag': helpfulTag,
        'created_at': createdAt,
      };
}
