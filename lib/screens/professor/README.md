# `lib/screens/professor/`

## Responsibility
Provides the Professor Portal mode where instructors manage office hours, publish/block 5-minute slots, record outside-the-app appointments (walk-in/email/Telegram), and manage in-app student bookings and custom requests.

## Contents
- `professor_portal_screen.dart`: Instructor switcher, live presence status chips, appointment management (`Check In`, `Complete`, `Cancel`), and student request approval/decline.
- `professor_hours_screen.dart`: Interactive 5-minute slot blocker/reopener and new availability window publisher.
- `professor_external_booking_screen.dart`: Validated form for reserving 5–20 minute slots for outside-the-app appointments.

## Main Logic / Flow
All mutations go through `professorActionsProvider` -> `OfficeHoursRepository` REST/SQLite endpoints so slot availability updates immediately for students.

## Directory Dependencies
- **Uses:** `lib/core/`, `lib/models/`, `lib/state/professor_provider.dart`, `lib/state/bookings_provider.dart`, `lib/state/slots_provider.dart`, `lib/state/requests_provider.dart`, `lib/widgets/`
- **Used by:** `lib/core/app_router.dart`.
