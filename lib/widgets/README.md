# `lib/widgets/`

## Responsibility
Reusable, stateless presentation widgets free of business logic.

## Contents
- `app_shell_scaffold.dart`: Persistent 5-tab bottom `NavigationBar` wrapper for post-onboarding routes.
- `kiwi_app_bar.dart`: Standardized `AppBar` with Back (or Home fallback) and Home shortcut actions.
- `async_state_view.dart`: Renders loading spinners, error cards with a **Retry** button, and empty states for any Riverpod `AsyncValue`.
- `status_badge.dart`: Displays color-coded status pills (`Confirmed`, `Checked In`, `Completed`, `Cancelled`, `Pending`, `Accepted`, `Available`, etc.).
- `section_header.dart`: Renders a section title with an optional trailing action button.

## Main Logic / Flow
Screens pass domain models, `AsyncValue` states, and callbacks into these widgets so presentation remains uniform.

## Directory Dependencies
- **Uses:** `lib/core/`
- **Used by:** Upcoming feature screens and `test/`.
