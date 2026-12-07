import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/app_constants.dart';
import 'core/app_router.dart';
import 'core/app_theme.dart';
import 'data/embedded_dart_server.dart';
import 'data/local_database.dart';
import 'data/preferences_service.dart';
import 'state/app_dependencies_provider.dart';
import 'state/app_settings_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final sharedPrefs = await SharedPreferences.getInstance();
  final prefsService = PreferencesService(sharedPrefs);
  final localDb = await LocalDatabase.open(prefs: sharedPrefs);
  final embeddedServer = EmbeddedDartServer(localDb);
  await embeddedServer.start();

  runApp(
    ProviderScope(
      overrides: [
        appBootstrapProvider.overrideWithValue(
          AppBootstrap(
            prefs: prefsService,
            localDb: localDb,
            embeddedServer: embeddedServer,
          ),
        ),
      ],
      child: const OfficeHoursApp(),
    ),
  );
}

/// Root MaterialApp configured with Riverpod theme state and GoRouter navigation.
class OfficeHoursApp extends ConsumerStatefulWidget {
  const OfficeHoursApp({super.key, this.initialLocation = '/splash'});

  final String initialLocation;

  @override
  ConsumerState<OfficeHoursApp> createState() => _OfficeHoursAppState();
}

class _OfficeHoursAppState extends ConsumerState<OfficeHoursApp> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _router = createAppRouter(initialLocation: widget.initialLocation);
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ref.watch(appSettingsProvider.select((s) => s.darkMode));

    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      routerConfig: _router,
    );
  }
}
