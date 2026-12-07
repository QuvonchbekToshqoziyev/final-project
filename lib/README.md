# `lib/`

## Responsibility
Root source directory for the OfficeHours · KIWI Flutter mobile application.

## Contents
- `main.dart`: Initializes `SharedPreferences`, `LocalDatabase`, and `EmbeddedDartServer`, then launches `OfficeHoursApp` inside Riverpod's `ProviderScope`.
- `core/`: Theme, static constants, named routes (`go_router`), form validators, and 5-minute date/time helpers.
- `models/`: Immutable domain classes and JSON serialization for cohorts, instructors, 5-minute slots, bookings, requests, reminders, notes, reviews, and AI suggestions.
- `data/`: Local `sqflite` database, `SharedPreferences` wrapper, embedded Dart HTTP server, HTTP `ApiClient`, Gemini AI REST service, and unified repository.
- `state/`: Riverpod 3.x `Notifier` and `AsyncNotifier` providers managing all application state outside widgets.
- `widgets/`: Reusable pure UI components (`AsyncStateView`, `InstructorCard`, `FiveMinSlotTile`, `BookingCard`, `StatusBadge`, `SectionHeader`).
- `screens/`: 38 distinct screens organized into 6 feature subdirectories across the 5 team members.

## Main Logic / Flow
`main.dart` bootstraps persistence and the embedded REST server, passes them via `appBootstrapProvider`, and renders `MaterialApp.router` driven by `createAppRouter`.

## Directory Dependencies
- **Uses:** `lib/core/`, `lib/data/`, `lib/state/`, `lib/screens/`
- **Used by:** Flutter runtime and `test/`.
