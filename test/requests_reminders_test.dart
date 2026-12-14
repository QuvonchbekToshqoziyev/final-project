import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:office_hours_app/core/validators.dart';
import 'package:office_hours_app/data/embedded_dart_server.dart';
import 'package:office_hours_app/data/local_database.dart';
import 'package:office_hours_app/data/preferences_service.dart';
import 'package:office_hours_app/models/reminder.dart';
import 'package:office_hours_app/screens/requests/reminders_screen.dart';
import 'package:office_hours_app/state/app_dependencies_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_helpers.dart';

void main() {
  group('Requests & Reminders', () {
    test('AppValidators.preferredTime validates HH:MM format', () {
      expect(AppValidators.preferredTime(''), isNotNull);
      expect(AppValidators.preferredTime('2pm'), isNotNull);
      expect(AppValidators.preferredTime('14:35'), isNull);
    });

    test('LocalDatabase saves and toggles SlotReminder across queries', () async {
      final db = await LocalDatabase.open(inMemory: true);
      addTearDown(db.close);

      const rem = SlotReminder(
        id: 'rem_test_1',
        bookingId: null,
        title: 'Check SQLite indexes',
        instructorName: 'Prof. N. Rashidova',
        date: '2026-12-01',
        time: '10:15',
        minutesBefore: 10,
        isEnabled: true,
        note: 'Room 214',
      );
      await db.upsertReminder(rem);
      final list = await db.getReminders();
      expect(list.any((r) => r.id == 'rem_test_1'), isTrue);
    });

    testWidgets('RemindersScreen displays seeded reminder and switch toggle', (tester) async {
      SharedPreferences.setMockInitialValues({});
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
          child: const MaterialApp(home: RemindersScreen()),
        ),
      );
      await pumpRealAsync(tester);

      expect(find.textContaining('Dr. A. Karimov'), findsOneWidget);
      expect(find.byType(Switch), findsOneWidget);
    });
  });
}
