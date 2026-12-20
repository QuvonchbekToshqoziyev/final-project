# OfficeHours · KIWI (Final Project)

**Team KIWI — Mobile Programming Final Project (Flutter 3.x + Dart 3.x)**

## What the App Does
University students at New Uzbekistan University often wait 5–6 hours for email replies just to schedule a quick office-hour question, or struggle to find an instructor's room and availability. **OfficeHours · KIWI** solves this with:
- **5-Minute Granular Slots**: Reserve a single 5-minute check-in or select up to 4 consecutive blocks (10, 15, or 20 minutes).
- **41 Reachable Screens via `go_router`**: Full onboarding, cohort filtering, instructor search, interactive 5-minute slot grid, campus room finder, booking lifecycle (book, check-in timer, reschedule, cancel), custom requests, reminders, notifications, meeting notes, reviews, analytics, settings, and a 3-screen Professor Portal.
- **Dart on Frontend & Backend**: Pure Dart REST API (`backend/` using `shelf` + `sqlite3`) plus an embedded `dart:io` `HttpServer` + `sqflite` SQLite persistence inside Flutter so the app runs seamlessly with zero setup.
- **Gemini AI Integration**: Google Gemini REST API (`gemini-2.0-flash`) with an intelligent offline fallback to craft concise meeting reasons, 5-minute talking points, and instructor recommendations.
- **Persistent Storage**: `sqflite` + `shared_preferences` so bookings, reminders, favorites, AI prep history, theme, and profile survive app restarts.

## Screenshots

| Onboarding | Home Hub | Instructors | 5-Min Slot Picker |
| :---: | :---: | :---: | :---: |
| <img src="screenshots/1_onboarding.png" width="200" alt="Onboarding"> | <img src="screenshots/2_home.png" width="200" alt="Home Hub"> | <img src="screenshots/3_instructors.png" width="200" alt="Instructors"> | <img src="screenshots/4_five_min_grid.png" width="200" alt="5-Minute Slot Picker"> |
| **My Bookings** | **Booking Details** | **AI Prep Hub** | **Professor Portal** |
| <img src="screenshots/5_my_bookings.png" width="200" alt="My Bookings"> | <img src="screenshots/6_booking_detail.png" width="200" alt="Booking Details"> | <img src="screenshots/7_ai_hub.png" width="200" alt="AI Prep Hub"> | <img src="screenshots/8_professor_portal.png" width="200" alt="Professor Portal"> |

## How to Run
1. **Install dependencies and run tests:**
   ```bash
   flutter pub get
   flutter analyze
   flutter test
   ```
2. **Run the Flutter app** (Embedded Dart REST Server starts automatically on localhost):
   ```bash
   flutter run
   ```
3. **(Optional) Run the standalone Dart backend server:**
   ```bash
   cd backend
   dart pub get
   dart test
   dart run bin/server.dart
   ```
   Then switch **Use Embedded Dart REST Server** off in the app's **Settings** screen to point at `http://127.0.0.1:8080` (or `http://10.0.2.2:8080` on Android emulator).

## Team KIWI — Member Contributions

| Member | Role | Screens / Features Coded |
| :--- | :--- | :--- |
| **Quvonchbek** (Team Lead) | Core Architecture, Routing, Discovery & Professor Portal | `SplashScreen`, `OnboardingScreen`, `StudentSetupScreen`, `HomeShellScreen`, `InstructorsListScreen`, `CohortDirectoryScreen`, `InstructorSearchScreen`, `DepartmentOverviewScreen`, `ProfessorPortalScreen`, `ProfessorHoursScreen`, `ProfessorExternalBookingScreen`, `professor_provider.dart`, `app_router.dart`, `app_theme.dart`, `validators.dart`, `date_time_utils.dart`, domain models, shared widgets, `navigation_smoke_test.dart`, `all_screens_viewport_test.dart` |
| **Asrorjon** | 5-Minute Slot Engine & Campus Room Finder | `InstructorDetailScreen`, `FiveMinuteSlotGridScreen`, `SlotBlockCompareScreen`, `TodayFreeSlotsScreen`, `CampusMapScreen`, `RoomFinderScreen`, `InstructorWeeklyScheduleScreen`, `FavoriteInstructorsScreen`, `OfficeSlot` & `CampusRoom` models, `slots_provider.dart`, `five_min_slot_test.dart` |
| **Laziz** | Booking Lifecycle & Check-In Timer | `BookSlotScreen`, `QuickFiveMinBookScreen`, `BookingConfirmationScreen`, `MyBookingsScreen`, `BookingDetailScreen`, `CancelBookingScreen`, `RescheduleBookingScreen`, `BookingCheckInScreen`, `Booking` model, `bookings_provider.dart`, `booking_flow_test.dart` |
| **Davron** | Custom Requests, Reminders, Notes & Reviews | `InstructorRequestsScreen`, `RequestDetailScreen`, `RemindersScreen`, `ReminderFormScreen`, `NotificationsCenterScreen`, `MeetingNotesScreen`, `SessionReviewScreen`, request/reminder/review models & providers, `requests_reminders_test.dart` |
| **Behzod** | Dart REST Backend, Persistence, Gemini AI & Analytics | `backend/` (`shelf` + `sqlite3` server & tests), `LocalDatabase` (`sqflite`), `EmbeddedDartServer`, `ApiClient`, `GeminiAiService`, `PreferencesService`, `AiAssistantHubScreen`, `AiReasonGeneratorScreen`, `AiSlotAdvisorScreen`, `AiHistoryScreen`, `StudentAnalyticsScreen`, `ProfileScreen`, `SettingsScreen`, `ai_and_api_test.dart` |
