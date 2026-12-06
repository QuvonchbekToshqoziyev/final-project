# `lib/screens/requests/`

## Responsibility
Implements custom instructor time requests, local reminders, in-app notifications, meeting notes, and post-session reviews (Davron).

## Contents
- `instructor_requests_screen.dart`: Validated custom time request form + list of Pending/Accepted/Declined requests.
- `request_detail_screen.dart`: Displays `:requestId` details, instructor reply, and demo accept action.
- `reminders_screen.dart`: Lists local SQLite reminders with enable/disable switches and delete actions.
- `reminder_form_screen.dart`: Validated form for creating custom pre-meeting reminders.
- `notifications_center_screen.dart`: Activity feed for booking confirmations and request updates.
- `meeting_notes_screen.dart`: Persists student takeaways and action items per `:bookingId`.
- `session_review_screen.dart`: Star rating, helpful tag chips, and validated review submission.

## Main Logic / Flow
Providers (`requestsProvider`, `remindersProvider`, `notificationsProvider`, `reviewsProvider`) keep requests synced over REST and reminders/notes/notifications persisted in SQLite.

## Directory Dependencies
- **Uses:** `lib/core/`, `lib/models/`, `lib/state/`, `lib/widgets/`
- **Used by:** `lib/core/app_router.dart`.
