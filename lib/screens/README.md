# `lib/screens/`

## Responsibility
Organizes all 41 distinct Flutter screens into 7 feature subdirectories divided cleanly among the 5 Team KIWI members.

## Contents
- `onboarding/`: Splash, Onboarding slides, Student Setup form, and Home Dashboard shell (Quvonchbek).
- `instructors/`: Instructors list, Cohort directory, Search, and Department overview (Quvonchbek).
- `slots/`: Instructor detail, 5-minute slot grid picker, Compare windows, Today free slots, Campus map, Room finder, Weekly schedule, and Favorites (Asrorjon).
- `bookings/`: Book slot form, Quick 5-min book, Confirmation, My Bookings, Detail, Cancel, Reschedule, and Check-in timer (Laziz).
- `requests/`: Instructor custom time requests, Request detail, Reminders, Reminder form, Notifications, Meeting notes, and Session review (Davron).
- `ai_profile/`: AI hub, AI reason writer, AI slot advisor, AI history, Analytics, Profile, and Settings (Behzod).
- `professor/`: Professor Portal dashboard, Manage Hours 5-min slot editor, and Add Outside-App Appointment form (Team KIWI).

## Main Logic / Flow
Each screen reads Riverpod providers from `lib/state/`, renders loading/error(Retry)/empty states via `AsyncStateView`, and navigates using `GoRouter` named routes in `lib/core/app_router.dart`.

## Directory Dependencies
- **Uses:** `lib/core/`, `lib/models/`, `lib/state/`, `lib/widgets/`
- **Used by:** `lib/core/app_router.dart`.
