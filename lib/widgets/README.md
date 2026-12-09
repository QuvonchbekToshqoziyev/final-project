# `lib/widgets/`

## Responsibility
Reusable, stateless presentation widgets free of business logic.

## Contents
- `app_shell_scaffold.dart`: Persistent 5-tab bottom `NavigationBar` wrapper for all post-onboarding routes.
- `kiwi_app_bar.dart`: Standardized `AppBar` with reliable Back (or Home fallback) and Home shortcut actions.
- `async_state_view.dart`: Renders loading spinners, error cards with a **Retry** button, and empty states for any Riverpod `AsyncValue`.
- `status_badge.dart`: Displays color-coded status pills (`Confirmed`, `Checked In`, `Completed`, `Cancelled`, `Pending`, `Accepted`, `Available`, etc.).
- `instructor_card.dart`: Renders an instructor summary card with avatar initials, room, rating, cohort chips, and favorite button.
- `five_min_slot_tile.dart`: Renders one 5-minute slot block in Available, Selected, or Booked state.
- `booking_card.dart`: Displays booking date, 5-minute time range, duration, room, topic, and status badge.
- `section_header.dart`: Renders a section title with an optional trailing action button.

## Main Logic / Flow
Screens pass domain models and callbacks into these widgets so presentation remains clean and consistent across all 38 screens.

## Directory Dependencies
- **Uses:** `lib/core/`, `lib/models/`
- **Used by:** `lib/screens/` and `test/`.
