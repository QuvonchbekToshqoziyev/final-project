# `lib/screens/instructors/`

## Responsibility
Implements instructor browsing, cohort filtering, advanced search, and department grouping (Quvonchbek).

## Contents
- `instructors_list_screen.dart`: Main instructor list with cohort `ChoiceChip` filters and favorite toggling.
- `cohort_directory_screen.dart`: Displays instructors and metadata for a specific `:cohortCode` route argument.
- `instructor_search_screen.dart`: Filters instructors by name/subject/room query, department, and live availability.
- `department_overview_screen.dart`: Displays faculty filtered by `:department` route argument.

## Main Logic / Flow
Screens watch `instructorsProvider` / `allInstructorsProvider` and navigate to `InstructorDetailScreen` when a card is tapped.

## Directory Dependencies
- **Uses:** `lib/core/`, `lib/state/instructors_provider.dart`, `lib/widgets/`
- **Used by:** `lib/core/app_router.dart`.
