import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:office_hours_app/core/app_router.dart';
import 'package:office_hours_app/data/embedded_dart_server.dart';
import 'package:office_hours_app/data/local_database.dart';
import 'package:office_hours_app/data/preferences_service.dart';
import 'package:office_hours_app/main.dart';
import 'package:office_hours_app/state/app_dependencies_provider.dart';
import 'package:office_hours_app/widgets/kiwi_app_bar.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_helpers.dart';

List<GoRoute> _collectRoutes(List<RouteBase> bases) {
  final result = <GoRoute>[];
  for (final r in bases) {
    if (r is GoRoute) {
      result.add(r);
      result.addAll(_collectRoutes(r.routes));
    } else if (r is ShellRoute) {
      result.addAll(_collectRoutes(r.routes));
    }
  }
  return result;
}

void main() {
  test('GoRouter registers at least 35 distinct named routes inside persistent shell', () {
    final router = createAppRouter();
    final routes = _collectRoutes(router.configuration.routes);
    expect(routes.length, greaterThanOrEqualTo(35));
    expect(routes.any((r) => r.path.contains(':instructorId')), isTrue);
    expect(routes.any((r) => r.path.contains(':bookingId')), isTrue);
  });

  testWidgets('Persistent bottom nav stays identical across pages and sub-pages expose Back + Home',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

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
        child: const OfficeHoursApp(initialLocation: '/home'),
      ),
    );
    await pumpRealAsync(tester);

    expect(find.textContaining('Hello,'), findsOneWidget);
    expect(find.byType(NavigationDestination), findsNWidgets(5));

    // Tap Instructors bottom tab -> same 5 bottom destinations remain
    await tester.tap(find.text('Instructors'));
    await pumpRealAsync(tester);
    expect(find.byType(NavigationDestination), findsNWidgets(5));
    expect(find.text('Dr. A. Karimov'), findsOneWidget);

    // Open Instructor Detail -> same 5 bottom destinations + Back & Home buttons
    await tester.tap(find.text('Dr. A. Karimov'));
    await pumpRealAsync(tester);
    expect(find.byType(NavigationDestination), findsNWidgets(5));
    final appBarHome = find.descendant(
      of: find.byType(KiwiAppBar),
      matching: find.byTooltip('Home'),
    );
    expect(find.byTooltip('Back'), findsOneWidget);
    expect(appBarHome, findsOneWidget);

    // Tap Home icon in AppBar -> lands cleanly back on Dashboard
    await tester.tap(appBarHome);
    await pumpRealAsync(tester);
    expect(find.textContaining('Hello,'), findsOneWidget);
  });
}
