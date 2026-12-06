import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_constants.dart';
import '../models/student_profile.dart';

/// Persists lightweight student preferences, session setup, and API settings.
class PreferencesService {
  PreferencesService(this._prefs);

  final SharedPreferences _prefs;

  static const _kOnboardingDone = 'onboarding_done';
  static const _kStudentName = 'student_name';
  static const _kStudentId = 'student_id';
  static const _kStudentCohort = 'student_cohort';
  static const _kStudentEmail = 'student_email';
  static const _kDefaultSlotMins = 'default_slot_mins';
  static const _kDarkMode = 'dark_mode';
  static const _kUseEmbeddedServer = 'use_embedded_server';
  static const _kExternalServerUrl = 'external_server_url';
  static const _kSimulateNetworkError = 'simulate_network_error';
  static const _kGeminiApiKey = 'gemini_api_key';

  bool get isOnboardingComplete => _prefs.getBool(_kOnboardingDone) ?? false;

  Future<void> setOnboardingComplete(bool value) => _prefs.setBool(_kOnboardingDone, value);

  StudentProfile loadProfile() {
    return StudentProfile(
      fullName: _prefs.getString(_kStudentName) ?? StudentProfile.guest.fullName,
      studentId: _prefs.getString(_kStudentId) ?? StudentProfile.guest.studentId,
      cohort: _prefs.getString(_kStudentCohort) ?? StudentProfile.guest.cohort,
      email: _prefs.getString(_kStudentEmail) ?? StudentProfile.guest.email,
      defaultSlotMinutes: _prefs.getInt(_kDefaultSlotMins) ?? 5,
    );
  }

  Future<void> saveProfile(StudentProfile profile) async {
    await _prefs.setString(_kStudentName, profile.fullName);
    await _prefs.setString(_kStudentId, profile.studentId);
    await _prefs.setString(_kStudentCohort, profile.cohort);
    await _prefs.setString(_kStudentEmail, profile.email);
    await _prefs.setInt(_kDefaultSlotMins, profile.defaultSlotMinutes);
  }

  bool get isDarkMode => _prefs.getBool(_kDarkMode) ?? false;
  Future<void> setDarkMode(bool value) => _prefs.setBool(_kDarkMode, value);

  bool get useEmbeddedServer => _prefs.getBool(_kUseEmbeddedServer) ?? true;
  Future<void> setUseEmbeddedServer(bool value) => _prefs.setBool(_kUseEmbeddedServer, value);

  String get externalServerUrl =>
      _prefs.getString(_kExternalServerUrl) ?? AppConstants.defaultExternalServerUrl;
  Future<void> setExternalServerUrl(String url) => _prefs.setString(_kExternalServerUrl, url);

  bool get simulateNetworkError => _prefs.getBool(_kSimulateNetworkError) ?? false;
  Future<void> setSimulateNetworkError(bool value) => _prefs.setBool(_kSimulateNetworkError, value);

  String get geminiApiKey => _prefs.getString(_kGeminiApiKey) ?? '';
  Future<void> setGeminiApiKey(String key) => _prefs.setString(_kGeminiApiKey, key.trim());
}
