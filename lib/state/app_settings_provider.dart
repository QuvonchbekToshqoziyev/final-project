import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_dependencies_provider.dart';

class AppSettingsState {
  const AppSettingsState({
    required this.darkMode,
    required this.useEmbeddedServer,
    required this.externalServerUrl,
    required this.simulateNetworkError,
    required this.geminiApiKey,
    required this.onboardingComplete,
  });

  final bool darkMode;
  final bool useEmbeddedServer;
  final String externalServerUrl;
  final bool simulateNetworkError;
  final String geminiApiKey;
  final bool onboardingComplete;

  AppSettingsState copyWith({
    bool? darkMode,
    bool? useEmbeddedServer,
    String? externalServerUrl,
    bool? simulateNetworkError,
    String? geminiApiKey,
    bool? onboardingComplete,
  }) {
    return AppSettingsState(
      darkMode: darkMode ?? this.darkMode,
      useEmbeddedServer: useEmbeddedServer ?? this.useEmbeddedServer,
      externalServerUrl: externalServerUrl ?? this.externalServerUrl,
      simulateNetworkError: simulateNetworkError ?? this.simulateNetworkError,
      geminiApiKey: geminiApiKey ?? this.geminiApiKey,
      onboardingComplete: onboardingComplete ?? this.onboardingComplete,
    );
  }
}

class AppSettingsNotifier extends Notifier<AppSettingsState> {
  @override
  AppSettingsState build() {
    final prefs = ref.watch(preferencesServiceProvider);
    return AppSettingsState(
      darkMode: prefs.isDarkMode,
      useEmbeddedServer: prefs.useEmbeddedServer,
      externalServerUrl: prefs.externalServerUrl,
      simulateNetworkError: prefs.simulateNetworkError,
      geminiApiKey: prefs.geminiApiKey,
      onboardingComplete: prefs.isOnboardingComplete,
    );
  }

  Future<void> setDarkMode(bool value) async {
    await ref.read(preferencesServiceProvider).setDarkMode(value);
    state = state.copyWith(darkMode: value);
  }

  Future<void> setUseEmbeddedServer(bool value) async {
    await ref.read(preferencesServiceProvider).setUseEmbeddedServer(value);
    state = state.copyWith(useEmbeddedServer: value);
  }

  Future<void> setExternalServerUrl(String url) async {
    await ref.read(preferencesServiceProvider).setExternalServerUrl(url);
    state = state.copyWith(externalServerUrl: url);
  }

  Future<void> setSimulateNetworkError(bool value) async {
    await ref.read(preferencesServiceProvider).setSimulateNetworkError(value);
    state = state.copyWith(simulateNetworkError: value);
  }

  Future<void> setGeminiApiKey(String key) async {
    await ref.read(preferencesServiceProvider).setGeminiApiKey(key);
    state = state.copyWith(geminiApiKey: key.trim());
  }

  Future<void> completeOnboarding() async {
    await ref.read(preferencesServiceProvider).setOnboardingComplete(true);
    state = state.copyWith(onboardingComplete: true);
  }
}

final appSettingsProvider = NotifierProvider<AppSettingsNotifier, AppSettingsState>(
  AppSettingsNotifier.new,
);
