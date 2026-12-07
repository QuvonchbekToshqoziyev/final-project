# `lib/screens/ai_profile/`

## Responsibility
Implements the Gemini AI assistant screens, personal time-saved analytics, student profile, and app/backend diagnostics settings (Behzod).

## Contents
- `ai_assistant_hub_screen.dart`: Entry hub showing Gemini connection mode and links to AI tools.
- `ai_reason_generator_screen.dart`: Generates concise booking reasons + 5-min talking points and returns text to `BookSlotScreen`.
- `ai_slot_advisor_screen.dart`: Recommends the best professor and ideal duration (5, 10, or 15 min) for a student topic.
- `ai_history_screen.dart`: Lists saved AI suggestions persisted in SQLite.
- `student_analytics_screen.dart`: Visualizes bookings, 5-min slots used, and hours saved vs the 5–6h email survey baseline.
- `profile_screen.dart`: Shows student identity, cohort badge, and shortcuts to favorites, reminders, and settings.
- `settings_screen.dart`: Manages persisted dark theme, embedded vs external Dart server mode, simulated network error toggle, Gemini API key, and DB reset.

## Main Logic / Flow
`AiReasonGeneratorScreen` and `AiSlotAdvisorScreen` call `aiAdviceProvider`, which routes through `GeminiAiService` and saves outputs into SQLite history.

## Directory Dependencies
- **Uses:** `lib/core/`, `lib/models/`, `lib/state/`, `lib/widgets/`
- **Used by:** `lib/core/app_router.dart`.
