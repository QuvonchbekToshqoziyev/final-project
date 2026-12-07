# `lib/core/`

## Responsibility
Shared cross-cutting configuration, routing, theming, validation, and 5-minute time utilities.

## Contents
- `app_constants.dart`: Static domain constants (cohorts, departments, slot durations, cancellation reasons) and `AppRoutes` route names.
- `app_theme.dart`: Material 3 light and dark `ThemeData` definitions using Team KIWI's navy and sky-blue palette.
- `app_router.dart`: Configures `GoRouter` with all 38 named routes and parameterized path arguments (`:instructorId`, `:slotId`, `:bookingId`, `:requestId`, `:cohortCode`, `:department`, `:roomNumber`).
- `validators.dart`: Static `Form` validators (`requiredField`, `bookingReason` >=10 chars, `studentId`, `universityEmail`, `preferredTime`).
- `date_time_utils.dart`: Friendly date formatting and 5-minute slot window generator/minute converters.

## Main Logic / Flow
Provides deterministic pure functions and configuration consumed by screens, models, and tests without holding mutable state.

## Directory Dependencies
- **Uses:** `lib/screens/` (in `app_router.dart` only)
- **Used by:** `lib/main.dart`, `lib/models/`, `lib/data/`, `lib/state/`, `lib/widgets/`, `lib/screens/`, and `test/`.
