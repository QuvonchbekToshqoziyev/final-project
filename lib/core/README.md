# `lib/core/`

## Responsibility
Shared cross-cutting configuration, theming, validation, and 5-minute time utilities.

## Contents
- `app_constants.dart`: Static domain constants (cohorts, departments, slot durations, cancellation reasons) and `AppRoutes` route names.
- `app_theme.dart`: Material 3 light and dark `ThemeData` definitions using Team KIWI's navy and sky-blue palette.
- `validators.dart`: Static `Form` validators (`requiredField`, `bookingReason` >=10 chars, `studentId`, `universityEmail`, `preferredTime`).
- `date_time_utils.dart`: Friendly date formatting and 5-minute slot window generator/minute converters.

## Main Logic / Flow
Provides deterministic pure functions and constants consumed by models, widgets, screens, and tests without holding mutable state.

## Directory Dependencies
- **Uses:** Flutter Material & `intl`
- **Used by:** `lib/models/`, `lib/widgets/`, and `test/`.
