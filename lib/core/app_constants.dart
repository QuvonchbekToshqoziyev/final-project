/// Application-wide static constants, route names, and domain defaults.
class AppConstants {
  AppConstants._();

  static const String appName = 'OfficeHours · KIWI';
  static const String teamName = 'Team KIWI';
  static const String universityName = 'New Uzbekistan University';

  static const List<String> cohorts = ['All', 'SE-24', 'SE-25', 'CS-24', 'AI-24'];
  static const List<String> studentCohorts = ['SE-24', 'SE-25', 'CS-24', 'AI-24'];
  static const List<String> departments = [
    'All',
    'Software Engineering',
    'Computer Science',
    'AI & Data Science',
  ];

  static const List<int> slotDurationsMinutes = [5, 10, 15, 20];

  static const List<String> topicCategories = [
    'Quick Question (5 min)',
    'Project Scope',
    'Homework / Lab Help',
    'Exam Prep',
    'Database Design',
    'Code Review',
  ];

  static const List<String> cancellationReasons = [
    'Question already resolved',
    'Schedule conflict with another class',
    'Need a longer 15-minute slot instead',
    'Booked wrong date/time by mistake',
    'Other',
  ];

  static const String defaultExternalServerUrl = 'http://127.0.0.1:8080';
  static const int baselineEmailReplyHours = 5;
}

/// Named route identifiers used across `go_router`.
class AppRoutes {
  AppRoutes._();

  static const String splash = 'splash';
  static const String onboarding = 'onboarding';
  static const String setup = 'setup';
  static const String home = 'home';

  // Quvonchbek — Instructors & Discovery
  static const String instructors = 'instructors';
  static const String cohortDirectory = 'cohort_directory';
  static const String instructorSearch = 'instructor_search';
  static const String departmentOverview = 'department_overview';

  // Asrorjon — 5-Minute Slots & Campus Rooms
  static const String instructorDetail = 'instructor_detail';
  static const String fiveMinSlotGrid = 'five_min_slot_grid';
  static const String slotCompare = 'slot_compare';
  static const String todayFreeSlots = 'today_free_slots';
  static const String campusMap = 'campus_map';
  static const String roomFinder = 'room_finder';
  static const String instructorWeekly = 'instructor_weekly';
  static const String favoriteInstructors = 'favorite_instructors';

  // Laziz — Bookings & Check-In
  static const String bookSlot = 'book_slot';
  static const String quickFiveMinBook = 'quick_five_min_book';
  static const String bookingConfirmed = 'booking_confirmed';
  static const String bookings = 'bookings';
  static const String bookingDetail = 'booking_detail';
  static const String cancelBooking = 'cancel_booking';
  static const String rescheduleBooking = 'reschedule_booking';
  static const String bookingCheckIn = 'booking_check_in';

  // Davron — Requests, Reminders, Notifications, Notes & Reviews
  static const String requests = 'requests';
  static const String requestDetail = 'request_detail';
  static const String reminders = 'reminders';
  static const String reminderForm = 'reminder_form';
  static const String notifications = 'notifications';
  static const String meetingNotes = 'meeting_notes';
  static const String sessionReview = 'session_review';

  // Behzod — AI Assistant, Analytics, Profile & Settings
  static const String aiHub = 'ai_hub';
  static const String aiReasonGenerator = 'ai_reason_generator';
  static const String aiSlotAdvisor = 'ai_slot_advisor';
  static const String aiHistory = 'ai_history';
  static const String analytics = 'analytics';
  static const String profile = 'profile';
  static const String settings = 'settings';

  // Team KIWI — Professor Portal
  static const String professorPortal = 'professor_portal';
  static const String professorHours = 'professor_hours';
  static const String professorExternalBooking = 'professor_external_booking';
}
