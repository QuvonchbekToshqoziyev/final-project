import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/ai_suggestion.dart';
import '../models/instructor.dart';
import 'api_client.dart';

/// Integrates Google Gemini REST API for generating 5-minute office-hour agendas,
/// with an intelligent offline fallback when no Gemini API key is configured.
class GeminiAiService {
  GeminiAiService({
    required this.httpClient,
    required this.apiKeyProvider,
    required this.simulateErrorProvider,
  });

  final http.Client httpClient;
  final String Function() apiKeyProvider;
  final bool Function() simulateErrorProvider;

  Future<AiSuggestion> generateSuggestion({
    required String prompt,
    required List<Instructor> instructors,
    int? preferredMinutes,
  }) async {
    if (simulateErrorProvider()) {
      throw const ApiException('AI request interrupted (simulated error). Tap Retry to try again.');
    }

    final cleanPrompt = prompt.trim();
    if (cleanPrompt.isEmpty) {
      throw const ApiException('Please describe your question or topic first.');
    }

    final apiKey = apiKeyProvider().trim();
    if (apiKey.isNotEmpty) {
      try {
        return await _callGeminiRest(
          apiKey: apiKey,
          prompt: cleanPrompt,
          instructors: instructors,
          preferredMinutes: preferredMinutes,
        );
      } catch (e) {
        // Re-throw explicit API errors if key was provided so user sees Retry UI.
        if (e is ApiException) rethrow;
        throw ApiException('Gemini API unreachable: $e');
      }
    }

    // Offline / no-key deterministic advisor so demo works 100% without paid keys.
    await Future<void>.delayed(const Duration(milliseconds: 350));
    return _offlineAdvisor(
      prompt: cleanPrompt,
      instructors: instructors,
      preferredMinutes: preferredMinutes,
    );
  }

  Future<AiSuggestion> _callGeminiRest({
    required String apiKey,
    required String prompt,
    required List<Instructor> instructors,
    int? preferredMinutes,
  }) async {
    final instSummary = instructors
        .map((i) => '${i.id}: ${i.name} (${i.subject}, ${i.room})')
        .join('; ');

    final systemInstruction = '''
You are an academic office-hours assistant at New Uzbekistan University.
Available instructors: $instSummary.
Respond ONLY in valid JSON with keys:
"recommended_instructor_id" (one of the IDs above),
"recommended_duration_minutes" (5, 10, or 15),
"generated_reason" (1 crisp sentence >= 15 chars suitable for booking a slot),
"talking_points" (array of 3 concise bullet strings).
Student request (${preferredMinutes ?? 'auto'} min preference): $prompt
''';

    final uri = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key=$apiKey',
    );

    final response = await httpClient
        .post(
          uri,
          headers: {'content-type': 'application/json'},
          body: jsonEncode({
            'contents': [
              {
                'parts': [
                  {'text': systemInstruction}
                ]
              }
            ],
            'generationConfig': {'temperature': 0.3},
          }),
        )
        .timeout(const Duration(seconds: 12));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException('Gemini API error (${response.statusCode}). Check your API key or Retry.');
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final candidates = decoded['candidates'] as List?;
    final text = candidates?.first?['content']?['parts']?.first?['text'] as String? ?? '';
    final jsonMatch = RegExp(r'\{[\s\S]*\}').firstMatch(text);
    if (jsonMatch == null) {
      return _offlineAdvisor(
        prompt: prompt,
        instructors: instructors,
        preferredMinutes: preferredMinutes,
      );
    }

    final parsed = jsonDecode(jsonMatch.group(0)!) as Map<String, dynamic>;
    final recId = parsed['recommended_instructor_id'] as String? ?? instructors.first.id;
    final matched = instructors.firstWhere(
      (i) => i.id == recId,
      orElse: () => instructors.first,
    );
    final rawDuration = (parsed['recommended_duration_minutes'] as num?)?.toInt() ?? 5;
    final duration = [5, 10, 15, 20].contains(rawDuration) ? rawDuration : 5;

    return AiSuggestion(
      id: 'ai_${DateTime.now().millisecondsSinceEpoch}',
      prompt: prompt,
      recommendedInstructorId: matched.id,
      recommendedInstructorName: matched.name,
      recommendedDurationMinutes: duration,
      generatedReason: parsed['generated_reason'] as String? ?? 'Focused discussion on: $prompt',
      talkingPoints: (parsed['talking_points'] as List?)?.cast<String>() ??
          const ['State exact problem', 'Show current attempt', 'Confirm next step'],
      source: 'gemini',
      createdAt: DateTime.now().toIso8601String(),
    );
  }

  AiSuggestion _offlineAdvisor({
    required String prompt,
    required List<Instructor> instructors,
    int? preferredMinutes,
  }) {
    final lower = prompt.toLowerCase();
    Instructor matched = instructors.isNotEmpty
        ? instructors.first
        : const Instructor(
            id: 'inst_karimov',
            name: 'Dr. A. Karimov',
            subject: 'Mobile Programming',
            department: 'Software Engineering',
            room: 'Room 305',
            building: 'Main Academic Block',
            cohorts: ['SE-24'],
            bio: '',
            officeHoursSummary: '',
            presenceStatus: 'available',
            rating: 4.9,
            avgReplyMinutes: 8,
          );

    for (final inst in instructors) {
      if ((lower.contains('sql') || lower.contains('database') || lower.contains('sqlite')) &&
          inst.id == 'inst_rashidova') {
        matched = inst;
        break;
      }
      if ((lower.contains('graph') ||
              lower.contains('algorithm') ||
              lower.contains('dp') ||
              lower.contains('dijkstra')) &&
          inst.id == 'inst_yusupov') {
        matched = inst;
        break;
      }
      if ((lower.contains('uml') || lower.contains('pattern') || lower.contains('design')) &&
          inst.id == 'inst_aliyeva') {
        matched = inst;
        break;
      }
      if ((lower.contains('ai') || lower.contains('ml') || lower.contains('gemini')) &&
          inst.id == 'inst_tursunov') {
        matched = inst;
        break;
      }
      if ((lower.contains('network') || lower.contains('http') || lower.contains('api')) &&
          inst.id == 'inst_kadirova') {
        matched = inst;
        break;
      }
    }

    final duration = preferredMinutes ??
        (prompt.length < 45 && !lower.contains('architecture') && !lower.contains('debug') ? 5 : 10);

    final compactTopic = prompt.length > 72 ? '${prompt.substring(0, 72)}...' : prompt;
    final generatedReason =
        '${duration == 5 ? 'Quick 5-min check' : 'Focused $duration-min review'} on $compactTopic';

    return AiSuggestion(
      id: 'ai_${DateTime.now().millisecondsSinceEpoch}',
      prompt: prompt,
      recommendedInstructorId: matched.id,
      recommendedInstructorName: matched.name,
      recommendedDurationMinutes: duration,
      generatedReason: generatedReason,
      talkingPoints: [
        '1. Summarize your exact blocker in 30 seconds ($compactTopic).',
        '2. Open the specific code, query, or slide in advance.',
        '3. Confirm the single action item before the $duration-min timer ends.',
      ],
      source: 'offline_heuristic',
      createdAt: DateTime.now().toIso8601String(),
    );
  }
}
