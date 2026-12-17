import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:office_hours_app/data/embedded_dart_server.dart';
import 'package:office_hours_app/data/local_database.dart';
import 'package:office_hours_app/data/preferences_service.dart';
import 'package:office_hours_app/screens/professor/professor_hours_screen.dart';
import 'package:office_hours_app/screens/professor/professor_portal_screen.dart';
import 'package:office_hours_app/state/app_dependencies_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_helpers.dart';

void main() {
  testWidgets('ProfessorPortalScreen toggles live instructor presence status', (tester) async {
    SharedPreferences.setMockInitialValues({'onboarding_done': true});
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
        child: const MaterialApp(home: ProfessorPortalScreen()),
      ),
    );
    await pumpRealAsync(tester);

    expect(find.text('Dr. A. Karimov'), findsOneWidget);
    await tester.tap(find.text('In Meeting'));
    await pumpRealAsync(tester);

    final updated = (await tester.runAsync(() => db.getInstructor('inst_karimov')))!;
    expect(updated.presenceStatus, 'in_meeting');
  });

  testWidgets('ProfessorHoursScreen marks an open slot reserved for an outside-app student',
      (tester) async {
    SharedPreferences.setMockInitialValues({'onboarding_done': true});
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
        child: const MaterialApp(home: ProfessorHoursScreen()),
      ),
    );
    await pumpRealAsync(tester);

    await tester.ensureVisible(find.text('14:10'));
    await tester.tap(find.text('14:10'));
    await tester.pumpAndSettle();

    expect(find.text('Mark Reserved for Outside-App Student'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'Azizbek SE-24');
    await tester.tap(find.text('Mark Reserved'));
    await pumpRealAsync(tester);

    final bookings = (await tester.runAsync(() => db.getBookings()))!;
    expect(bookings.any((b) => b.reason.contains('Azizbek SE-24')), isTrue);
  });
}
