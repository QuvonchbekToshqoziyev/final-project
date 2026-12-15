import '../core/date_time_utils.dart';
import '../models/app_notification.dart';
import '../models/booking.dart';
import '../models/campus_room.dart';
import '../models/cohort.dart';
import '../models/instructor.dart';
import '../models/instructor_request.dart';
import '../models/meeting_note.dart';
import '../models/office_slot.dart';
import '../models/reminder.dart';
import '../models/session_review.dart';

/// Shared seed fixture bundle used by both SQLite (`LocalDatabase`) and Web storage.
class SeedFixtures {
  const SeedFixtures({
    required this.cohorts,
    required this.rooms,
    required this.instructors,
    required this.slots,
    required this.bookings,
    required this.requests,
    required this.reminders,
    required this.notifications,
    required this.notes,
    required this.reviews,
    required this.favorites,
  });

  final List<Cohort> cohorts;
  final List<CampusRoom> rooms;
  final List<Instructor> instructors;
  final List<OfficeSlot> slots;
  final List<Booking> bookings;
  final List<InstructorRequest> requests;
  final List<SlotReminder> reminders;
  final List<AppNotification> notifications;
  final List<MeetingNote> notes;
  final List<SessionReview> reviews;
  final Set<String> favorites;

  static SeedFixtures build() {
    const cohorts = [
      Cohort(code: 'SE-24', title: 'Software Engineering 2024', department: 'Software Engineering', studentCount: 34),
      Cohort(code: 'SE-25', title: 'Software Engineering 2025', department: 'Software Engineering', studentCount: 38),
      Cohort(code: 'CS-24', title: 'Computer Science 2024', department: 'Computer Science', studentCount: 32),
      Cohort(code: 'AI-24', title: 'Artificial Intelligence 2024', department: 'AI & Data Science', studentCount: 28),
    ];

    const rooms = [
      CampusRoom(
        roomNumber: 'Room 305',
        building: 'Main Academic Block',
        floor: 3,
        wing: 'East Wing',
        landmarks: 'Take elevator near Central Lobby to 3rd floor, turn right past CS Lab.',
      ),
      CampusRoom(
        roomNumber: 'Room 214',
        building: 'Main Academic Block',
        floor: 2,
        wing: 'North Wing',
        landmarks: 'Second floor opposite the Database Systems seminar room.',
      ),
      CampusRoom(
        roomNumber: 'Room 410',
        building: 'Innovation Wing',
        floor: 4,
        wing: 'West Wing',
        landmarks: 'Fourth floor next to the Algorithms & Competitive Programming hub.',
      ),
      CampusRoom(
        roomNumber: 'Room 118',
        building: 'Design & Media Block',
        floor: 1,
        wing: 'South Wing',
        landmarks: 'Ground floor near the student coworking atrium.',
      ),
      CampusRoom(
        roomNumber: 'Room 322',
        building: 'AI Research Center',
        floor: 3,
        wing: 'North Wing',
        landmarks: 'Third floor past the Robotics studio.',
      ),
      CampusRoom(
        roomNumber: 'Room 204',
        building: 'Main Academic Block',
        floor: 2,
        wing: 'West Wing',
        landmarks: 'Second floor beside the Dean office.',
      ),
      CampusRoom(
        roomNumber: 'Atrium Study Lounge',
        building: 'Main Academic Block',
        floor: 1,
        wing: 'Central Atrium',
        landmarks: 'Ground floor main entrance, open tables beside the campus coffee bar.',
      ),
      CampusRoom(
        roomNumber: 'Collaboration Pod A',
        building: 'Innovation Wing',
        floor: 2,
        wing: 'East Wing',
        landmarks: 'Second floor glass pod near the Robotics & Hackathon open zone.',
      ),
      CampusRoom(
        roomNumber: 'AI Commons Hub',
        building: 'AI Research Center',
        floor: 1,
        wing: 'South Wing',
        landmarks: 'Ground floor shared student-faculty meetup tables opposite Reception.',
      ),
    ];

    const instructors = [
      Instructor(
        id: 'inst_karimov',
        name: 'Dr. A. Karimov',
        subject: 'Mobile Programming',
        department: 'Software Engineering',
        room: 'Room 305',
        building: 'Main Academic Block',
        cohorts: ['SE-24', 'SE-25'],
        bio: 'Specializes in Flutter architecture, Riverpod state management, and mobile UX.',
        officeHoursSummary: 'Tue & Thu 14:00–15:00 (5-min slots)',
        presenceStatus: 'available',
        rating: 4.9,
        avgReplyMinutes: 8,
      ),
      Instructor(
        id: 'inst_rashidova',
        name: 'Prof. N. Rashidova',
        subject: 'Databases & SQL',
        department: 'Software Engineering',
        room: 'Room 214',
        building: 'Main Academic Block',
        cohorts: ['SE-24', 'CS-24'],
        bio: 'Focuses on relational schema design, query optimization, and SQLite.',
        officeHoursSummary: 'Wed & Fri 10:00–11:00 (5-min slots)',
        presenceStatus: 'available',
        rating: 4.8,
        avgReplyMinutes: 12,
      ),
      Instructor(
        id: 'inst_yusupov',
        name: 'Dr. S. Yusupov',
        subject: 'Algorithms & Data Structures',
        department: 'Computer Science',
        room: 'Room 410',
        building: 'Innovation Wing',
        cohorts: ['CS-24', 'SE-24', 'AI-24'],
        bio: 'Competitive programming coach and graph algorithms researcher.',
        officeHoursSummary: 'Mon & Thu 15:00–16:00 (5-min slots)',
        presenceStatus: 'in_meeting',
        rating: 4.9,
        avgReplyMinutes: 10,
      ),
      Instructor(
        id: 'inst_aliyeva',
        name: 'Ms. D. Aliyeva',
        subject: 'Software Design',
        department: 'Software Engineering',
        room: 'Room 118',
        building: 'Design & Media Block',
        cohorts: ['SE-25', 'SE-24'],
        bio: 'Teaches clean architecture, UML modeling, and design patterns.',
        officeHoursSummary: 'Tue & Fri 11:00–12:00 (5-min slots)',
        presenceStatus: 'available',
        rating: 4.7,
        avgReplyMinutes: 15,
      ),
      Instructor(
        id: 'inst_tursunov',
        name: 'Dr. B. Tursunov',
        subject: 'Applied Machine Learning',
        department: 'AI & Data Science',
        room: 'Room 322',
        building: 'AI Research Center',
        cohorts: ['AI-24', 'CS-24'],
        bio: 'Advises student capstone projects on LLMs, Gemini APIs, and Edge AI.',
        officeHoursSummary: 'Wed & Thu 16:00–17:00 (5-min slots)',
        presenceStatus: 'available',
        rating: 4.9,
        avgReplyMinutes: 9,
      ),
      Instructor(
        id: 'inst_kadirova',
        name: 'Ms. M. Kadirova',
        subject: 'Computer Networks',
        department: 'Computer Science',
        room: 'Room 204',
        building: 'Main Academic Block',
        cohorts: ['CS-24', 'SE-25'],
        bio: 'Guides labs on REST APIs, HTTP protocols, and backend security.',
        officeHoursSummary: 'Mon & Wed 13:00–14:00 (5-min slots)',
        presenceStatus: 'away',
        rating: 4.6,
        avgReplyMinutes: 18,
      ),
    ];

    final now = DateTime.now();
    final dates = List.generate(4, (offset) => DateTimeUtils.formatIsoDate(now.add(Duration(days: offset))));
    const startHours = <String, int>{
      'inst_karimov': 14,
      'inst_rashidova': 10,
      'inst_yusupov': 15,
      'inst_aliyeva': 11,
      'inst_tursunov': 16,
      'inst_kadirova': 13,
    };

    final slots = <OfficeSlot>[];
    String? karimovSlot0;
    String? karimovSlot1;
    String? rashidovaSlot2;

    for (final inst in instructors) {
      final windows = DateTimeUtils.generateFiveMinuteWindows(
        startHour: startHours[inst.id] ?? 14,
        durationBlocks: 12,
      );
      for (var dayIdx = 0; dayIdx < dates.length; dayIdx++) {
        final d = dates[dayIdx];
        for (var step = 0; step < windows.length; step++) {
          final slotId = '${inst.id}_${d}_$step';
          var isBooked = false;
          String? bookingId;
          if (inst.id == 'inst_karimov' && dayIdx == 0 && (step == 0 || step == 1)) {
            isBooked = true;
            bookingId = 'bk_seed_1';
            if (step == 0) karimovSlot0 = slotId;
            if (step == 1) karimovSlot1 = slotId;
          } else if (inst.id == 'inst_rashidova' && dayIdx == 1 && step == 2) {
            isBooked = true;
            bookingId = 'bk_seed_2';
            rashidovaSlot2 = slotId;
          } else if (inst.id == 'inst_yusupov' && dayIdx == 0 && step == 5) {
            isBooked = true;
            bookingId = 'bk_seed_3';
          }

          slots.add(
            OfficeSlot(
              id: slotId,
              instructorId: inst.id,
              date: d,
              startTime: windows[step].$1,
              endTime: windows[step].$2,
              durationMinutes: 5,
              isBooked: isBooked,
              bookingId: bookingId,
            ),
          );
        }
      }
    }

    final bookings = [
      Booking(
        id: 'bk_seed_1',
        instructorId: 'inst_karimov',
        instructorName: 'Dr. A. Karimov',
        room: 'Room 305',
        slotIds: [karimovSlot0 ?? 's1', karimovSlot1 ?? 's2'],
        date: dates[0],
        startTime: '14:00',
        endTime: '14:10',
        durationMinutes: 10,
        topicCategory: 'Project Scope',
        reason: 'Review 5-minute slot Riverpod state layout for Team KIWI final app.',
        prepNotes: 'Bring go_router tree and SQLite ER diagram.',
        status: BookingStatus.confirmed,
        createdAt: now.toIso8601String(),
      ),
      Booking(
        id: 'bk_seed_2',
        instructorId: 'inst_rashidova',
        instructorName: 'Prof. N. Rashidova',
        room: 'Room 214',
        slotIds: [rashidovaSlot2 ?? 's3'],
        date: dates[1],
        startTime: '10:10',
        endTime: '10:15',
        durationMinutes: 5,
        topicCategory: 'Database Design',
        reason: 'Check composite index on 5-minute office-hour slots table.',
        prepNotes: 'Ask about foreign keys in sqflite.',
        status: BookingStatus.confirmed,
        createdAt: now.toIso8601String(),
      ),
      Booking(
        id: 'bk_seed_3',
        instructorId: 'inst_yusupov',
        instructorName: 'Dr. S. Yusupov',
        room: 'Room 410',
        slotIds: ['inst_yusupov_${dates[0]}_5'],
        date: dates[0],
        startTime: '15:25',
        endTime: '15:30',
        durationMinutes: 5,
        topicCategory: 'Exam Prep',
        reason: 'Clarify Dijkstra priority queue runtime proof from Lab 6.',
        prepNotes: 'Reviewed lecture slides 12-15.',
        status: BookingStatus.completed,
        createdAt: now.subtract(const Duration(days: 2)).toIso8601String(),
      ),
    ];

    final requests = [
      InstructorRequest(
        id: 'req_seed_1',
        instructorId: 'inst_rashidova',
        instructorName: 'Prof. N. Rashidova',
        preferredDate: dates[2],
        preferredTime: '11:30',
        durationMinutes: 10,
        reason: 'Need extra 10-min feedback on SQLite migration script before demo.',
        status: RequestStatus.pending,
        instructorReply: '',
        createdAt: now.toIso8601String(),
      ),
      InstructorRequest(
        id: 'req_seed_2',
        instructorId: 'inst_yusupov',
        instructorName: 'Dr. S. Yusupov',
        preferredDate: dates[3],
        preferredTime: '16:15',
        durationMinutes: 5,
        reason: 'Quick 5-min check on recursion tree boundary case.',
        status: RequestStatus.accepted,
        instructorReply: 'Confirmed for Room 410 at 16:15.',
        createdAt: now.subtract(const Duration(days: 1)).toIso8601String(),
      ),
    ];

    final reminders = [
      SlotReminder(
        id: 'rem_seed_1',
        bookingId: 'bk_seed_1',
        title: 'Dr. A. Karimov · 10-min slot',
        instructorName: 'Dr. A. Karimov',
        date: dates[0],
        time: '14:00',
        minutesBefore: 10,
        isEnabled: true,
        note: 'Head to Room 305 (Main Academic Block, 3rd floor).',
      ),
    ];

    final notifications = [
      AppNotification(
        id: 'notif_seed_1',
        title: 'Booking Confirmed · Dr. A. Karimov',
        body: 'Your 10-minute slot (${dates[0]} at 14:00–14:10) in Room 305 is confirmed.',
        category: 'booking',
        createdAt: now.subtract(const Duration(minutes: 40)).toIso8601String(),
        isRead: false,
        relatedRoute: '/bookings/bk_seed_1',
      ),
      AppNotification(
        id: 'notif_seed_2',
        title: 'Request Accepted · Dr. S. Yusupov',
        body: 'Dr. S. Yusupov accepted your 5-min custom request for 16:15.',
        category: 'request',
        createdAt: now.subtract(const Duration(hours: 3)).toIso8601String(),
        isRead: false,
        relatedRoute: '/requests/req_seed_2',
      ),
    ];

    final notes = [
      MeetingNote(
        id: 'note_seed_1',
        bookingId: 'bk_seed_3',
        content: 'Confirmed O((V + E) log V) complexity with binary heap adjacency list.',
        actionItems: 'Rewrite Lab 6 test case #4 before Friday.',
        updatedAt: now.subtract(const Duration(days: 1)).toIso8601String(),
      ),
    ];

    final reviews = [
      SessionReview(
        id: 'rev_seed_1',
        instructorId: 'inst_yusupov',
        bookingId: 'bk_seed_3',
        rating: 5,
        comment: '5-minute slot was focused and solved my graph question right away!',
        helpfulTag: '5 min was enough',
        createdAt: now.subtract(const Duration(days: 1)).toIso8601String(),
      ),
    ];

    return SeedFixtures(
      cohorts: cohorts,
      rooms: rooms,
      instructors: instructors,
      slots: slots,
      bookings: bookings,
      requests: requests,
      reminders: reminders,
      notifications: notifications,
      notes: notes,
      reviews: reviews,
      favorites: {'inst_karimov', 'inst_tursunov'},
    );
  }
}
