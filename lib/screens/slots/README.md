# `lib/screens/slots/`

## Responsibility
Provides instructor details, interactive 5-minute granular slot selection, weekly availability overview, and saved favorites (Asrorjon).

## Contents
- `instructor_detail_screen.dart`: Shows instructor profile, live status, room badge, and upcoming 5-min slots.
- `five_min_slot_grid_screen.dart`: Interactive grid supporting 1–4 consecutive 5-minute blocks (5 to 20 min).
- `today_free_slots_screen.dart`: Feed of immediately bookable 5-minute slots across campus today.
- `instructor_weekly_schedule_screen.dart`: Multi-day availability bars with tappable quick-book time chips.
- `favorite_instructors_screen.dart`: Lists saved favorite instructors persisted in SQLite.

## Main Logic / Flow
`FiveMinuteSlotGridScreen` validates contiguity with `OfficeSlot.areConsecutive`, stores picked IDs in `selectedSlotIdsProvider`, and routes to `BookSlotScreen`.

## Directory Dependencies
- **Uses:** `lib/core/`, `lib/models/`, `lib/state/slots_provider.dart`, `lib/state/instructors_provider.dart`, `lib/widgets/`
- **Used by:** `lib/core/app_router.dart`.
