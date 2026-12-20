# `lib/screens/instructors/`

## Responsibility
Implements instructor browsing, combined cohort & department filtering, and advanced search (Quvonchbek).

## Contents
- `instructors_list_screen.dart`: Main instructor list with cohort `ChoiceChip` filters and favorite toggling.
- `cohort_directory_screen.dart`: Combined cohort & department directory accepting `:cohortCode` route argument.
- `instructor_search_screen.dart`: Filters instructors by name/subject/room query, department, and live availability.

## Main Logic / Flow
Screens watch `instructorsProvider` / `allInstructorsProvider` and navigate to `InstructorDetailScreen` when a card is tapped.

## Directory Dependencies
- **Uses:** `lib/core/`, `lib/state/instructors_provider.dart`, `lib/widgets/`
- **Used by:** `lib/core/app_router.dart`.
