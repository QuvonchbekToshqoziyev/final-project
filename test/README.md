# `test/`

## Responsibility
Unit and widget test suite verifying domain logic, form validation, SQLite persistence, REST error/retry recovery, AI fallback, and navigation routes.

## Contents
- `all_screens_viewport_test.dart`: Mounts all 38 routes at `390x844` phone viewport and verifies zero overflows or runtime exceptions.
- `test_helpers.dart`: Provides an in-memory `MockClient` wired to `LocalDatabase` for deterministic widget testing.
- `widget_test.dart`: Verifies `OfficeHoursApp` startup and onboarding rendering.
- `five_min_slot_test.dart`: Tests 5-minute slot generation, contiguity validation, selection summary, and `FiveMinSlotTile` widget behavior.
- `booking_flow_test.dart`: Tests booking reason validation, SQLite create/cancel persistence, and `BookSlotScreen` form validation UI.
- `requests_reminders_test.dart`: Tests `HH:MM` time validation, SQLite reminder storage, and `RemindersScreen` rendering.
- `ai_and_api_test.dart`: Tests `PreferencesService` persistence, `GeminiAiService` advisor + error throwing, and `InstructorsListScreen` Error/Retry recovery.
- `navigation_smoke_test.dart`: Verifies 35+ named GoRouter routes (with parameterized arguments) and `HomeShellScreen` rendering.

## Main Logic / Flow
Tests use in-memory SQLite (`LocalDatabase.open(inMemory: true)`), mock `SharedPreferences`, and a real localhost `EmbeddedDartServer` overridden via `appBootstrapProvider`.

## Directory Dependencies
- **Uses:** `lib/core/`, `lib/models/`, `lib/data/`, `lib/state/`, `lib/widgets/`, `lib/screens/`, `lib/main.dart`
- **Used by:** `flutter test`.
