# `lib/screens/onboarding/`

## Responsibility
Handles app startup routing, first-run onboarding, student profile registration, and the main bottom-navigation dashboard shell (Quvonchbek).

## Contents
- `splash_screen.dart`: Checks persisted onboarding status and redirects to `/onboarding` or `/home`.
- `onboarding_screen.dart`: 3-slide `PageView` introducing 5-minute slots, campus room finder, and AI prep.
- `student_setup_screen.dart`: Validated `Form` saving student name, ID, email, cohort, and default slot duration.
- `home_shell_screen.dart`: 4-tab `NavigationBar` shell with dashboard stats, quick actions, and upcoming bookings.

## Main Logic / Flow
`SplashScreen` reads `appSettingsProvider`, `StudentSetupScreen` persists `StudentProfile` via `studentProfileProvider`, and `HomeShellScreen` coordinates navigation into every module.

## Directory Dependencies
- **Uses:** `lib/core/`, `lib/models/`, `lib/state/`, `lib/widgets/`
- **Used by:** `lib/core/app_router.dart`.
