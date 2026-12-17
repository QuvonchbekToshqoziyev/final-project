import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:office_hours_app/data/embedded_dart_server.dart';
import 'package:office_hours_app/data/local_database.dart';
import 'package:office_hours_app/data/preferences_service.dart';
import 'package:office_hours_app/main.dart';
import 'package:office_hours_app/state/app_dependencies_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_helpers.dart';

void main() {
  for (final entry in <(String, Size, bool)>[
    ('small phone 320x568', const Size(320, 568), false),
    ('standard phone 390x844', const Size(390, 844), false),
    ('dark mode phone 390x844', const Size(390, 844), true),
    ('tablet 1024x768', const Size(1024, 768), false),
  ]) {
    final (label, size, dark) = entry;
    testWidgets('All 41 screens render cleanly on $label with zero overflows or errors',
        (tester) async {
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));

    SharedPreferences.setMockInitialValues({'onboarding_done': true, 'dark_mode': dark});
    final prefs = PreferencesService(await SharedPreferences.getInstance());
    final db = (await tester.runAsync(() => LocalDatabase.open(inMemory: true)))!;
    final server = EmbeddedDartServer(db);
    addTearDown(() => tester.runAsync(db.close));

    final karimovSlots = (await tester.runAsync(() => db.getInstructorSlots('inst_karimov')))!;
    final freeSlot = karimovSlots.firstWhere((s) => !s.isBooked);

    final routes = <String>[
      '/onboarding',
      '/setup',
      '/home',
      '/instructors',
      '/instructors/search',
      '/instructors/favorites',
      '/cohorts/SE-24',
      '/departments/Software%20Engineering',
      '/instructors/inst_karimov',
      '/instructors/inst_karimov/slots',
      '/instructors/inst_karimov/weekly',
      '/slots/compare',
      '/slots/today',
      '/campus/buildings',
      '/campus/room/Room%20305',
      '/book/quick/inst_karimov',
      '/book/inst_karimov/${freeSlot.id}',
      '/bookings/confirmed/bk_seed_1',
      '/bookings',
      '/bookings/bk_seed_1',
      '/bookings/bk_seed_1/cancel',
      '/bookings/bk_seed_1/reschedule',
      '/bookings/bk_seed_1/checkin',
      '/bookings/bk_seed_3/notes',
      '/bookings/bk_seed_3/review',
      '/requests',
      '/requests/req_seed_1',
      '/reminders',
      '/reminders/new',
      '/notifications',
      '/ai',
      '/ai/reason-writer',
      '/ai/advisor',
      '/ai/history',
      '/analytics',
      '/profile',
      '/settings',
      '/professor',
      '/professor/hours',
      '/professor/external-booking',
    ];

    final failures = <String>[];

    for (final route in routes) {
      await tester.pumpWidget(
        ProviderScope(
          key: ValueKey(route),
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
          child: OfficeHoursApp(initialLocation: route),
        ),
      );
      await pumpRealAsync(tester, cycles: 3);

      dynamic ex;
      while ((ex = tester.takeException()) != null) {
        failures.add('[$route] $ex');
      }
    }

    // Verify SplashScreen transitions cleanly after its 500ms timer.
    await tester.pumpWidget(
      ProviderScope(
        key: const ValueKey('/splash'),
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
        child: const OfficeHoursApp(initialLocation: '/splash'),
      ),
    );
    await tester.pump(const Duration(milliseconds: 600));
    await pumpRealAsync(tester, cycles: 3);
    dynamic splashEx;
    while ((splashEx = tester.takeException()) != null) {
      failures.add('[/splash] $splashEx');
    }

    expect(failures, isEmpty, reason: failures.join('\n'));
    });
  }
}
