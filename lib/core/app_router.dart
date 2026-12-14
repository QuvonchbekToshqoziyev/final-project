import 'package:go_router/go_router.dart';

import '../screens/ai_profile/ai_assistant_hub_screen.dart';
import '../screens/ai_profile/ai_history_screen.dart';
import '../screens/ai_profile/ai_reason_generator_screen.dart';
import '../screens/ai_profile/ai_slot_advisor_screen.dart';
import '../screens/ai_profile/profile_screen.dart';
import '../screens/ai_profile/settings_screen.dart';
import '../screens/ai_profile/student_analytics_screen.dart';
import '../screens/bookings/book_slot_screen.dart';
import '../screens/bookings/booking_check_in_screen.dart';
import '../screens/bookings/booking_confirmation_screen.dart';
import '../screens/bookings/booking_detail_screen.dart';
import '../screens/bookings/cancel_booking_screen.dart';
import '../screens/bookings/my_bookings_screen.dart';
import '../screens/bookings/quick_five_min_book_screen.dart';
import '../screens/bookings/reschedule_booking_screen.dart';
import '../screens/instructors/cohort_directory_screen.dart';
import '../screens/instructors/department_overview_screen.dart';
import '../screens/instructors/instructor_search_screen.dart';
import '../screens/instructors/instructors_list_screen.dart';
import '../screens/onboarding/home_shell_screen.dart';
import '../screens/onboarding/onboarding_screen.dart';
import '../screens/onboarding/splash_screen.dart';
import '../screens/onboarding/student_setup_screen.dart';
import '../screens/professor/professor_external_booking_screen.dart';
import '../screens/professor/professor_hours_screen.dart';
import '../screens/professor/professor_portal_screen.dart';
import '../screens/requests/instructor_requests_screen.dart';
import '../screens/requests/meeting_notes_screen.dart';
import '../screens/requests/notifications_center_screen.dart';
import '../screens/requests/reminder_form_screen.dart';
import '../screens/requests/reminders_screen.dart';
import '../screens/requests/request_detail_screen.dart';
import '../screens/requests/session_review_screen.dart';
import '../screens/slots/campus_map_screen.dart';
import '../screens/slots/favorite_instructors_screen.dart';
import '../screens/slots/five_min_slot_grid_screen.dart';
import '../screens/slots/instructor_detail_screen.dart';
import '../screens/slots/instructor_weekly_schedule_screen.dart';
import '../screens/slots/room_finder_screen.dart';
import '../screens/slots/slot_block_compare_screen.dart';
import '../screens/slots/today_free_slots_screen.dart';
import '../widgets/app_shell_scaffold.dart';
import 'app_constants.dart';

/// Builds the centralized GoRouter with 38 named routes and a persistent bottom-nav ShellRoute.
GoRouter createAppRouter({String initialLocation = '/splash'}) {
  return GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        name: AppRoutes.splash,
        path: '/splash',
        builder: (_, _) => const SplashScreen(),
      ),
      GoRoute(
        name: AppRoutes.onboarding,
        path: '/onboarding',
        builder: (_, _) => const OnboardingScreen(),
      ),
      GoRoute(
        name: AppRoutes.setup,
        path: '/setup',
        builder: (_, _) => const StudentSetupScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) {
          return AppShellScaffold(
            currentLocation: state.uri.path,
            child: child,
          );
        },
        routes: [
          GoRoute(
            name: AppRoutes.home,
            path: '/home',
            pageBuilder: (_, _) => const NoTransitionPage(child: HomeShellScreen()),
          ),
          GoRoute(
            name: AppRoutes.instructors,
            path: '/instructors',
            pageBuilder: (_, _) => const NoTransitionPage(child: InstructorsListScreen()),
          ),
          GoRoute(
            name: AppRoutes.instructorSearch,
            path: '/instructors/search',
            builder: (_, _) => const InstructorSearchScreen(),
          ),
          GoRoute(
            name: AppRoutes.favoriteInstructors,
            path: '/instructors/favorites',
            builder: (_, _) => const FavoriteInstructorsScreen(),
          ),
          GoRoute(
            name: AppRoutes.cohortDirectory,
            path: '/cohorts/:cohortCode',
            builder: (_, state) => CohortDirectoryScreen(
              cohortCode: state.pathParameters['cohortCode']!,
            ),
          ),
          GoRoute(
            name: AppRoutes.departmentOverview,
            path: '/departments/:department',
            builder: (_, state) => DepartmentOverviewScreen(
              department: state.pathParameters['department']!,
            ),
          ),
          GoRoute(
            name: AppRoutes.instructorDetail,
            path: '/instructors/:instructorId',
            builder: (_, state) => InstructorDetailScreen(
              instructorId: state.pathParameters['instructorId']!,
            ),
          ),
          GoRoute(
            name: AppRoutes.fiveMinSlotGrid,
            path: '/instructors/:instructorId/slots',
            builder: (_, state) => FiveMinuteSlotGridScreen(
              instructorId: state.pathParameters['instructorId']!,
            ),
          ),
          GoRoute(
            name: AppRoutes.instructorWeekly,
            path: '/instructors/:instructorId/weekly',
            builder: (_, state) => InstructorWeeklyScheduleScreen(
              instructorId: state.pathParameters['instructorId']!,
            ),
          ),
          GoRoute(
            name: AppRoutes.slotCompare,
            path: '/slots/compare',
            builder: (_, _) => const SlotBlockCompareScreen(),
          ),
          GoRoute(
            name: AppRoutes.todayFreeSlots,
            path: '/slots/today',
            builder: (_, _) => const TodayFreeSlotsScreen(),
          ),
          GoRoute(
            name: AppRoutes.campusMap,
            path: '/campus/buildings',
            builder: (_, _) => const CampusMapScreen(),
          ),
          GoRoute(
            name: AppRoutes.roomFinder,
            path: '/campus/room/:roomNumber',
            builder: (_, state) => RoomFinderScreen(
              roomNumber: state.pathParameters['roomNumber']!,
            ),
          ),
          GoRoute(
            name: AppRoutes.quickFiveMinBook,
            path: '/book/quick/:instructorId',
            builder: (_, state) => QuickFiveMinBookScreen(
              instructorId: state.pathParameters['instructorId']!,
            ),
          ),
          GoRoute(
            name: AppRoutes.bookSlot,
            path: '/book/:instructorId/:slotId',
            builder: (_, state) => BookSlotScreen(
              instructorId: state.pathParameters['instructorId']!,
              slotId: state.pathParameters['slotId']!,
            ),
          ),
          GoRoute(
            name: AppRoutes.bookingConfirmed,
            path: '/bookings/confirmed/:bookingId',
            builder: (_, state) => BookingConfirmationScreen(
              bookingId: state.pathParameters['bookingId']!,
            ),
          ),
          GoRoute(
            name: AppRoutes.bookings,
            path: '/bookings',
            pageBuilder: (_, _) => const NoTransitionPage(child: MyBookingsScreen()),
          ),
          GoRoute(
            name: AppRoutes.bookingDetail,
            path: '/bookings/:bookingId',
            builder: (_, state) => BookingDetailScreen(
              bookingId: state.pathParameters['bookingId']!,
            ),
          ),
          GoRoute(
            name: AppRoutes.cancelBooking,
            path: '/bookings/:bookingId/cancel',
            builder: (_, state) => CancelBookingScreen(
              bookingId: state.pathParameters['bookingId']!,
            ),
          ),
          GoRoute(
            name: AppRoutes.rescheduleBooking,
            path: '/bookings/:bookingId/reschedule',
            builder: (_, state) => RescheduleBookingScreen(
              bookingId: state.pathParameters['bookingId']!,
            ),
          ),
          GoRoute(
            name: AppRoutes.bookingCheckIn,
            path: '/bookings/:bookingId/checkin',
            builder: (_, state) => BookingCheckInScreen(
              bookingId: state.pathParameters['bookingId']!,
            ),
          ),
          GoRoute(
            name: AppRoutes.meetingNotes,
            path: '/bookings/:bookingId/notes',
            builder: (_, state) => MeetingNotesScreen(
              bookingId: state.pathParameters['bookingId']!,
            ),
          ),
          GoRoute(
            name: AppRoutes.sessionReview,
            path: '/bookings/:bookingId/review',
            builder: (_, state) => SessionReviewScreen(
              bookingId: state.pathParameters['bookingId']!,
            ),
          ),
          GoRoute(
            name: AppRoutes.requests,
            path: '/requests',
            pageBuilder: (_, _) => const NoTransitionPage(child: InstructorRequestsScreen()),
          ),
          GoRoute(
            name: AppRoutes.requestDetail,
            path: '/requests/:requestId',
            builder: (_, state) => RequestDetailScreen(
              requestId: state.pathParameters['requestId']!,
            ),
          ),
          GoRoute(
            name: AppRoutes.reminders,
            path: '/reminders',
            builder: (_, _) => const RemindersScreen(),
          ),
          GoRoute(
            name: AppRoutes.reminderForm,
            path: '/reminders/new',
            builder: (_, _) => const ReminderFormScreen(),
          ),
          GoRoute(
            name: AppRoutes.notifications,
            path: '/notifications',
            builder: (_, _) => const NotificationsCenterScreen(),
          ),
          GoRoute(
            name: AppRoutes.aiHub,
            path: '/ai',
            builder: (_, _) => const AiAssistantHubScreen(),
          ),
          GoRoute(
            name: AppRoutes.aiReasonGenerator,
            path: '/ai/reason-writer',
            builder: (_, _) => const AiReasonGeneratorScreen(),
          ),
          GoRoute(
            name: AppRoutes.aiSlotAdvisor,
            path: '/ai/advisor',
            builder: (_, _) => const AiSlotAdvisorScreen(),
          ),
          GoRoute(
            name: AppRoutes.aiHistory,
            path: '/ai/history',
            builder: (_, _) => const AiHistoryScreen(),
          ),
          GoRoute(
            name: AppRoutes.analytics,
            path: '/analytics',
            builder: (_, _) => const StudentAnalyticsScreen(),
          ),
          GoRoute(
            name: AppRoutes.profile,
            path: '/profile',
            pageBuilder: (_, _) => const NoTransitionPage(child: ProfileScreen()),
          ),
          GoRoute(
            name: AppRoutes.settings,
            path: '/settings',
            builder: (_, _) => const SettingsScreen(),
          ),
          GoRoute(
            name: AppRoutes.professorPortal,
            path: '/professor',
            builder: (_, _) => const ProfessorPortalScreen(),
          ),
          GoRoute(
            name: AppRoutes.professorHours,
            path: '/professor/hours',
            builder: (_, _) => const ProfessorHoursScreen(),
          ),
          GoRoute(
            name: AppRoutes.professorExternalBooking,
            path: '/professor/external-booking',
            builder: (_, _) => const ProfessorExternalBookingScreen(),
          ),
        ],
      ),
    ],
  );
}
