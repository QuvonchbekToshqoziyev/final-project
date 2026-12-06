import 'dart:convert';

/// Stores an AI-generated office-hour agenda, reason, and slot duration suggestion.
class AiSuggestion {
  const AiSuggestion({
    required this.id,
    required this.prompt,
    required this.recommendedInstructorId,
    required this.recommendedInstructorName,
    required this.recommendedDurationMinutes,
    required this.generatedReason,
    required this.talkingPoints,
    required this.source,
    required this.createdAt,
  });

  final String id;
  final String prompt;
  final String recommendedInstructorId;
  final String recommendedInstructorName;
  final int recommendedDurationMinutes;
  final String generatedReason;
  final List<String> talkingPoints;
  final String source; // gemini | offline_heuristic
  final String createdAt;

  factory AiSuggestion.fromJson(Map<String, dynamic> json) {
    final rawPoints = json['talking_points'];
    final List<String> points;
    if (rawPoints is List) {
      points = rawPoints.cast<String>();
    } else if (json['talking_points_json'] is String) {
      points = (jsonDecode(json['talking_points_json'] as String) as List).cast<String>();
    } else {
      points = const [];
    }

    return AiSuggestion(
      id: json['id'] as String,
      prompt: json['prompt'] as String,
      recommendedInstructorId: json['recommended_instructor_id'] as String,
      recommendedInstructorName: json['recommended_instructor_name'] as String,
      recommendedDurationMinutes: (json['recommended_duration_minutes'] as num).toInt(),
      generatedReason: json['generated_reason'] as String,
      talkingPoints: points,
      source: json['source'] as String? ?? 'offline_heuristic',
      createdAt: json['created_at'] as String? ?? DateTime.now().toIso8601String(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'prompt': prompt,
        'recommended_instructor_id': recommendedInstructorId,
        'recommended_instructor_name': recommendedInstructorName,
        'recommended_duration_minutes': recommendedDurationMinutes,
        'generated_reason': generatedReason,
        'talking_points': talkingPoints,
        'source': source,
        'created_at': createdAt,
      };
}
