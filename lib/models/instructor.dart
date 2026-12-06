import 'dart:convert';

/// Represents an instructor whose office hours can be booked in 5-minute slots.
class Instructor {
  const Instructor({
    required this.id,
    required this.name,
    required this.subject,
    required this.department,
    required this.room,
    required this.building,
    required this.cohorts,
    required this.bio,
    required this.officeHoursSummary,
    required this.presenceStatus,
    required this.rating,
    required this.avgReplyMinutes,
  });

  final String id;
  final String name;
  final String subject;
  final String department;
  final String room;
  final String building;
  final List<String> cohorts;
  final String bio;
  final String officeHoursSummary;
  final String presenceStatus; // available | in_meeting | away
  final double rating;
  final int avgReplyMinutes;

  String get initials {
    final parts = name.replaceAll('.', '').split(' ').where((p) => p.isNotEmpty).toList();
    if (parts.length >= 2) {
      return '${parts[parts.length - 2][0]}${parts.last[0]}'.toUpperCase();
    }
    return name.isNotEmpty ? name[0].toUpperCase() : 'I';
  }

  factory Instructor.fromJson(Map<String, dynamic> json) {
    final rawCohorts = json['cohorts'];
    final List<String> cohortList;
    if (rawCohorts is List) {
      cohortList = rawCohorts.cast<String>();
    } else if (json['cohorts_json'] is String) {
      cohortList = (jsonDecode(json['cohorts_json'] as String) as List).cast<String>();
    } else {
      cohortList = const [];
    }

    return Instructor(
      id: json['id'] as String,
      name: json['name'] as String,
      subject: json['subject'] as String,
      department: json['department'] as String? ?? 'Software Engineering',
      room: json['room'] as String,
      building: json['building'] as String? ?? 'Main Academic Block',
      cohorts: cohortList,
      bio: json['bio'] as String? ?? '',
      officeHoursSummary: json['office_hours_summary'] as String? ?? '',
      presenceStatus: json['presence_status'] as String? ?? 'available',
      rating: (json['rating'] as num?)?.toDouble() ?? 4.8,
      avgReplyMinutes: (json['avg_reply_minutes'] as num?)?.toInt() ?? 10,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'subject': subject,
        'department': department,
        'room': room,
        'building': building,
        'cohorts': cohorts,
        'bio': bio,
        'office_hours_summary': officeHoursSummary,
        'presence_status': presenceStatus,
        'rating': rating,
        'avg_reply_minutes': avgReplyMinutes,
      };
}
