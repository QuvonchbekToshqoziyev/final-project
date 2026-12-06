# `lib/screens/slots/`

## Responsibility
Provides instructor details, interactive 5-minute granular slot selection, campus room navigation, and saved favorites (Asrorjon).

## Contents
- `instructor_detail_screen.dart`: Shows instructor profile, live status, room link, and upcoming 5-min slots.
- `five_min_slot_grid_screen.dart`: Interactive grid supporting 1–4 consecutive 5-minute blocks (5 to 20 min).
- `slot_block_compare_screen.dart`: Compares open 5-minute blocks across all instructors today.
- `today_free_slots_screen.dart`: Feed of immediately bookable 5-minute slots across campus today.
- `campus_map_screen.dart`: Lists university buildings, floors, and rooms to solve room-finding issues.
- `room_finder_screen.dart`: Displays walking landmarks and resident instructors for `:roomNumber`.
- `instructor_weekly_schedule_screen.dart`: Summarizes multi-day open 5-minute slots for an instructor.
- `favorite_instructors_screen.dart`: Lists saved favorite instructors persisted in SQLite.

## Main Logic / Flow
`FiveMinuteSlotGridScreen` validates contiguity with `OfficeSlot.areConsecutive`, stores picked IDs in `selectedSlotIdsProvider`, and routes to `BookSlotScreen`.

## Directory Dependencies
- **Uses:** `lib/core/`, `lib/models/`, `lib/state/slots_provider.dart`, `lib/state/instructors_provider.dart`, `lib/widgets/`
- **Used by:** `lib/core/app_router.dart`.
