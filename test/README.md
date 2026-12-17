# `test/`

## Responsibility
Unit and widget test suite verifying domain logic, form validation, SQLite persistence, REST error/retry recovery, AI fallback, and navigation routes.

## Contents
- `all_screens_viewport_test.dart`: Mounts all 41 routes across `320x568`, `390x844` (light & dark), and `1024x768` tablet viewports verifying zero overflows or exceptions.
- `test_helpers.dart`: Provides `WebLocalHttpClient` backed by `LocalDatabase` for deterministic widget testing.
- `widget_test.dart`: Verifies `OfficeHoursApp` startup and onboarding rendering.
- `five_min_slot_test.dart`: Tests 5-minute slot generation, contiguity validation, selection summary, and `FiveMinSlotTile` widget behavior.
- `booking_flow_test.dart`: Tests booking reason validation, SQLite create/cancel persistence, and `BookSlotScreen` form validation UI.
- `requests_reminders_test.dart`: Tests `HH:MM` time validation, SQLite reminder storage, and `RemindersScreen` rendering.
- `ai_and_api_test.dart`: Tests `PreferencesService` persistence, `GeminiAiService` advisor + error throwing, and `InstructorsListScreen` Error/Retry recovery.
- `navigation_smoke_test.dart`: Verifies 35+ named GoRouter routes (with parameterized arguments) and `HomeShellScreen` rendering.
- `professor_portal_test.dart`: Tests Professor Portal presence updates and one-tap outside-app slot reservation.

## Main Logic / Flow
Tests use in-memory SQLite (`LocalDatabase.open(inMemory: true)`), mock `SharedPreferences`, and a real localhost `EmbeddedDartServer` overridden via `appBootstrapProvider`.

## Directory Dependencies
- **Uses:** `lib/core/`, `lib/models/`, `lib/data/`, `lib/state/`, `lib/widgets/`, `lib/screens/`, `lib/main.dart`
- **Used by:** `flutter test`.
