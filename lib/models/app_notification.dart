/// In-app activity notification for booking confirmations, reminders, and replies.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.category,
    required this.createdAt,
    required this.isRead,
    this.relatedRoute,
  });

  final String id;
  final String title;
  final String body;
  final String category; // booking | reminder | request | system
  final String createdAt;
  final bool isRead;
  final String? relatedRoute;

  AppNotification copyWith({bool? isRead}) {
    return AppNotification(
      id: id,
      title: title,
      body: body,
      category: category,
      createdAt: createdAt,
      isRead: isRead ?? this.isRead,
      relatedRoute: relatedRoute,
    );
  }

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    final readRaw = json['is_read'];
    final read = readRaw is bool ? readRaw : (readRaw as num?) == 1;
    return AppNotification(
      id: json['id'] as String,
      title: json['title'] as String,
      body: json['body'] as String,
      category: json['category'] as String? ?? 'system',
      createdAt: json['created_at'] as String? ?? DateTime.now().toIso8601String(),
      isRead: read,
      relatedRoute: json['related_route'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'body': body,
        'category': category,
        'created_at': createdAt,
        'is_read': isRead ? 1 : 0,
        'related_route': relatedRoute,
      };
}
