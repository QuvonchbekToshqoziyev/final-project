# `lib/screens/bookings/`

## Responsibility
Manages the full booking lifecycle: form validation, express 5-minute booking, confirmation tickets, rescheduling, cancellation, and live check-in timer (Laziz).

## Contents
- `book_slot_screen.dart`: Validated `Form` (`AppValidators.bookingReason` >=10 chars) with AI draft button and confirmation.
- `quick_five_min_book_screen.dart`: Express 1-tap form reserving the earliest free 5-minute slot for an instructor.
- `booking_confirmation_screen.dart`: Displays booking ticket details and reminder shortcut.
- `my_bookings_screen.dart`: Filterable list (`All`, `Upcoming`, `Completed`, `Cancelled`) with empty/error states.
- `booking_detail_screen.dart`: Displays full booking metadata and links to check-in, notes, room directions, reschedule, and cancel.
- `cancel_booking_screen.dart`: Captures cancellation reason and releases reserved 5-minute slots.
- `reschedule_booking_screen.dart`: Lets the student pick a new open 5-minute slot for an existing booking.
- `booking_check_in_screen.dart`: Arrival check-in screen with a live 5–20 minute countdown timer.

## Main Logic / Flow
All mutations go through `bookingsProvider`, which invokes `OfficeHoursRepository` REST/SQLite methods and refreshes slot availability automatically.

## Directory Dependencies
- **Uses:** `lib/core/`, `lib/models/booking.dart`, `lib/state/bookings_provider.dart`, `lib/state/slots_provider.dart`, `lib/widgets/`
- **Used by:** `lib/core/app_router.dart`.
