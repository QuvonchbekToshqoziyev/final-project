import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:office_hours_app/data/api_client.dart';
import 'package:office_hours_app/data/embedded_dart_server.dart';
import 'package:office_hours_app/data/gemini_ai_service.dart';
import 'package:office_hours_app/data/local_database.dart';
import 'package:office_hours_app/data/preferences_service.dart';
import 'package:office_hours_app/models/student_profile.dart';
import 'package:office_hours_app/screens/instructors/instructors_list_screen.dart';
import 'package:office_hours_app/state/app_dependencies_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_helpers.dart';

void main() {
  group('AI Service, REST Error/Retry & Preferences Persistence', () {
    test('PreferencesService persists student profile and server settings', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = PreferencesService(await SharedPreferences.getInstance());
      await prefs.saveProfile(
        const StudentProfile(
          fullName: 'Behzod',
          studentId: '240222',
          cohort: 'CS-24',
          email: 'behzod@newuu.uz',
          defaultSlotMinutes: 10,
        ),
      );
      await prefs.setDarkMode(true);

      final reloaded = prefs.loadProfile();
      expect(reloaded.fullName, 'Behzod');
      expect(reloaded.cohort, 'CS-24');
      expect(reloaded.defaultSlotMinutes, 10);
      expect(prefs.isDarkMode, isTrue);
    });

    test('GeminiAiService offline advisor picks matching instructor and throws on simulated error', () async {
      final db = await LocalDatabase.open(inMemory: true);
      addTearDown(db.close);
      final instructors = await db.getInstructors();

      var simulateErr = false;
      final ai = GeminiAiService(
        httpClient: http.Client(),
        apiKeyProvider: () => '',
        simulateErrorProvider: () => simulateErr,
      );

      final advice = await ai.generateSuggestion(
        prompt: 'Need help with SQLite database join query',
        instructors: instructors,
      );
      expect(advice.recommendedInstructorId, 'inst_rashidova');
      expect(advice.talkingPoints.length, 3);

      simulateErr = true;
      expect(
        () => ai.generateSuggestion(prompt: 'test', instructors: instructors),
        throwsA(isA<ApiException>()),
      );
    });

    testWidgets('InstructorsListScreen displays Error + Retry when network fails and recovers on Retry',
        (tester) async {
      SharedPreferences.setMockInitialValues({'simulate_network_error': true});
      final prefs = PreferencesService(await SharedPreferences.getInstance());
      final db = (await tester.runAsync(() => LocalDatabase.open(inMemory: true)))!;
      final server = EmbeddedDartServer(db);
      addTearDown(() => tester.runAsync(db.close));

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appBootstrapProvider.overrideWithValue(
              AppBootstrap(
                prefs: prefs,
                localDb: db,
                embeddedServer: server,
                httpClient: createMockApiClient(db),
              ),
            ),
          ],
          child: const MaterialApp(home: InstructorsListScreen()),
        ),
      );
      await pumpRealAsync(tester);

      expect(find.text('Unable to load data'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);

      await prefs.setSimulateNetworkError(false);
      await tester.tap(find.text('Retry'));
      await pumpRealAsync(tester);

      expect(find.text('Dr. A. Karimov'), findsOneWidget);
    });
  });
}
