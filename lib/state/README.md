# `lib/state/`

## Responsibility
Consistent Riverpod 3.x state management layer separating business logic and async state from UI widgets.

## Contents
- `app_dependencies_provider.dart`: Injects `AppBootstrap`, `PreferencesService`, `LocalDatabase`, `EmbeddedDartServer`, `ApiClient`, `GeminiAiService`, and `OfficeHoursRepository`.
- `app_settings_provider.dart`: Manages persisted theme, server mode, error simulation toggle, Gemini key, and onboarding status.
- `profile_provider.dart`: Manages and persists the active `StudentProfile`.
- `instructors_provider.dart`: Manages cohort filter, search query, `instructorsProvider`, `cohortsProvider`, `campusRoomsProvider`, and `favoriteIdsProvider`.
- `slots_provider.dart`: Provides per-instructor 5-minute slots, today's free slots feed, and multi-slot selection state.
- `bookings_provider.dart`: Manages booking creation, status updates (check-in/complete/cancel), and slot rescheduling.
- `requests_provider.dart`: Manages custom instructor time requests and status updates.
- `reminders_provider.dart`: Manages local slot reminders (add, toggle, delete).
- `notifications_provider.dart`: Manages activity notifications (mark read, clear all).
- `reviews_provider.dart`: Manages session reviews and per-booking `meetingNoteProvider`.
- `ai_provider.dart`: Executes AI agenda/advisor generation and exposes saved AI history.
- `analytics_provider.dart`: Derives booking counts, 5-minute slot usage, and hours saved compared to the 5–6h email survey baseline.
- `professor_provider.dart`: Coordinates Professor Portal presence updates, publishing/blocking 5-min slots, external bookings, and request approvals.

## Main Logic / Flow
Providers watch `repositoryProvider`, expose `AsyncValue` states (`loading`, `error`, `data`) to `AsyncStateView`, and invalidate dependent slot/notification providers after mutations.

## Directory Dependencies
- **Uses:** `lib/core/`, `lib/models/`, `lib/data/`
- **Used by:** `lib/main.dart`, `lib/screens/`, and `test/`.
