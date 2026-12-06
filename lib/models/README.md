# `lib/models/`

## Responsibility
Immutable Dart domain models with JSON/SQLite serialization and pure domain helpers.

## Contents
- `cohort.dart`: `Cohort` model representing student groups (`SE-24`, `SE-25`, `CS-24`, `AI-24`).
- `instructor.dart`: `Instructor` model with subject, department, room, building, cohorts, presence status, and rating.
- `office_slot.dart`: `OfficeSlot` 5-minute slot model plus `areConsecutive` and `summarizeSelection` helpers.
- `booking.dart`: `Booking` and `BookingStatus` enum representing confirmed, checked-in, completed, or cancelled reservations.
- `instructor_request.dart`: `InstructorRequest` and `RequestStatus` enum for custom time requests.
- `campus_room.dart`: `CampusRoom` model storing building, floor, wing, and walking landmarks.
- `reminder.dart`: `SlotReminder` model for pre-meeting student alerts.
- `app_notification.dart`: `AppNotification` model for in-app booking and request activity updates.
- `meeting_note.dart`: `MeetingNote` model storing takeaways and action items per booking.
- `session_review.dart`: `SessionReview` model for post-session star ratings and feedback tags.
- `ai_suggestion.dart`: `AiSuggestion` model storing AI-generated booking reasons, recommended instructor, and talking points.
- `student_profile.dart`: `StudentProfile` model storing student identity, cohort, and default slot duration.

## Main Logic / Flow
All models expose `fromJson` and `toJson` factories so the same schemas work across SQLite (`sqflite`) and HTTP REST payloads.

## Directory Dependencies
- **Uses:** `lib/core/date_time_utils.dart` (in `office_slot.dart`)
- **Used by:** `lib/data/`, `lib/state/`, `lib/widgets/`, `lib/screens/`, and `test/`.
