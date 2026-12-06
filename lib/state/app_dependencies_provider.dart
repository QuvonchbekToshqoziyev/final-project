import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../data/api_client.dart';
import '../data/embedded_dart_server.dart';
import '../data/gemini_ai_service.dart';
import '../data/local_database.dart';
import '../data/office_hours_repository.dart';
import '../data/preferences_service.dart';
import '../data/web_local_http_client.dart';

/// Holds initialized core services injected at bootstrap in `main.dart`.
class AppBootstrap {
  const AppBootstrap({
    required this.prefs,
    required this.localDb,
    required this.embeddedServer,
    this.httpClient,
  });

  final PreferencesService prefs;
  final LocalDatabase localDb;
  final EmbeddedDartServer embeddedServer;
  final http.Client? httpClient;
}

final appBootstrapProvider = Provider<AppBootstrap>((ref) {
  throw UnimplementedError('appBootstrapProvider must be overridden in ProviderScope.');
});

final preferencesServiceProvider = Provider<PreferencesService>((ref) {
  return ref.watch(appBootstrapProvider).prefs;
});

final localDatabaseProvider = Provider<LocalDatabase>((ref) {
  return ref.watch(appBootstrapProvider).localDb;
});

final embeddedServerProvider = Provider<EmbeddedDartServer>((ref) {
  return ref.watch(appBootstrapProvider).embeddedServer;
});

final httpClientProvider = Provider<http.Client>((ref) {
  final bootstrap = ref.watch(appBootstrapProvider);
  final injected = bootstrap.httpClient;
  if (injected != null) return injected;
  final client = kIsWeb
      ? WebLocalHttpClient(
          db: bootstrap.localDb,
          useLocalStore: () => bootstrap.prefs.useEmbeddedServer,
        )
      : http.Client();
  ref.onDispose(client.close);
  return client;
});

final apiClientProvider = Provider<ApiClient>((ref) {
  final prefs = ref.watch(preferencesServiceProvider);
  final embedded = ref.watch(embeddedServerProvider);
  final httpClient = ref.watch(httpClientProvider);

  return ApiClient(
    httpClient: httpClient,
    baseUrlProvider: () =>
        prefs.useEmbeddedServer ? embedded.baseUrl : prefs.externalServerUrl,
    simulateErrorProvider: () => prefs.simulateNetworkError,
  );
});

final geminiAiServiceProvider = Provider<GeminiAiService>((ref) {
  final prefs = ref.watch(preferencesServiceProvider);
  final httpClient = ref.watch(httpClientProvider);
  return GeminiAiService(
    httpClient: httpClient,
    apiKeyProvider: () => prefs.geminiApiKey,
    simulateErrorProvider: () => prefs.simulateNetworkError,
  );
});

final repositoryProvider = Provider<OfficeHoursRepository>((ref) {
  return OfficeHoursRepository(
    apiClient: ref.watch(apiClientProvider),
    localDb: ref.watch(localDatabaseProvider),
    aiService: ref.watch(geminiAiServiceProvider),
  );
});
