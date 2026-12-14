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
  testWidgets('OfficeHoursApp boots onto Onboarding when first launched', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = PreferencesService(await SharedPreferences.getInstance());
    final db = await tester.runAsync(() => LocalDatabase.open(inMemory: true));
    final server = EmbeddedDartServer(db!);
    addTearDown(() async {
      await db.close();
    });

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
        child: const OfficeHoursApp(initialLocation: '/onboarding'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('5-Minute Granular Slots'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
  });
}
