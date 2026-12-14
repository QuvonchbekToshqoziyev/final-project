import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../core/date_time_utils.dart';
import '../models/ai_suggestion.dart';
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
import 'local_database_interface.dart';

/// Browser-compatible persistent store backed by `SharedPreferences` (`localStorage`).
class LocalDatabase implements LocalDatabaseStore {
  LocalDatabase._(this._prefs);

  final SharedPreferences? _prefs;
  static const _kStoreKey = 'kiwi_web_db_v1';

  late List<Cohort> _cohorts;
  late List<CampusRoom> _rooms;
  late List<Instructor> _instructors;
  late List<OfficeSlot> _slots;
  late List<Booking> _bookings;
  late List<InstructorRequest> _requests;
  late List<SlotReminder> _reminders;
  late List<AppNotification> _notifications;
  late Map<String, MeetingNote> _notes;
  late List<SessionReview> _reviews;
  late List<AiSuggestion> _aiHistory;
  late Set<String> _favorites;

  static Future<LocalDatabase> open({
    bool inMemory = false,
    SharedPreferences? prefs,
  }) async {
    final instance = LocalDatabase._(inMemory ? null : prefs);
    await instance._loadOrSeed();
    return instance;
  }

  Future<void> _loadOrSeed() async {
    final raw = _prefs?.getString(_kStoreKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        final map = jsonDecode(raw) as Map<String, dynamic>;
        _cohorts = (map['cohorts'] as List).cast<Map<String, dynamic>>().map(Cohort.fromJson).toList();
        _rooms = (map['rooms'] as List).cast<Map<String, dynamic>>().map(CampusRoom.fromJson).toList();
        _instructors = (map['instructors'] as List).cast<Map<String, dynamic>>().map(Instructor.fromJson).toList();
        _slots = (map['slots'] as List).cast<Map<String, dynamic>>().map(OfficeSlot.fromJson).toList();
        _bookings = (map['bookings'] as List).cast<Map<String, dynamic>>().map(Booking.fromJson).toList();
        _requests = (map['requests'] as List).cast<Map<String, dynamic>>().map(InstructorRequest.fromJson).toList();
        _reminders = (map['reminders'] as List).cast<Map<String, dynamic>>().map(SlotReminder.fromJson).toList();
        _notifications =
            (map['notifications'] as List).cast<Map<String, dynamic>>().map(AppNotification.fromJson).toList();
        _notes = {
          for (final n in (map['notes'] as List).cast<Map<String, dynamic>>().map(MeetingNote.fromJson))
            n.bookingId: n,
        };
        _reviews = (map['reviews'] as List).cast<Map<String, dynamic>>().map(SessionReview.fromJson).toList();
        _aiHistory = (map['aiHistory'] as List).cast<Map<String, dynamic>>().map(AiSuggestion.fromJson).toList();
        _favorites = (map['favorites'] as List).cast<String>().toSet();
        return;
      } catch (_) {}
    }
    await resetAndReseed();
  }

  Future<void> _persist() async {
    if (_prefs == null) return;
    final payload = jsonEncode({
      'cohorts': _cohorts.map((e) => e.toJson()).toList(),
      'rooms': _rooms.map((e) => e.toJson()).toList(),
      'instructors': _instructors.map((e) => e.toJson()).toList(),
      'slots': _slots.map((e) => e.toJson()).toList(),
      'bookings': _bookings.map((e) => e.toJson()).toList(),
      'requests': _requests.map((e) => e.toJson()).toList(),
      'reminders': _reminders.map((e) => e.toJson()).toList(),
      'notifications': _notifications.map((e) => e.toJson()).toList(),
      'notes': _notes.values.map((e) => e.toJson()).toList(),
      'reviews': _reviews.map((e) => e.toJson()).toList(),
      'aiHistory': _aiHistory.map((e) => e.toJson()).toList(),
      'favorites': _favorites.toList(),
    });
    await _prefs.setString(_kStoreKey, payload);
  }

  @override
  Future<void> resetAndReseed() async {
    _cohorts = [
      const Cohort(code: 'SE-24', title: 'Software Engineering 2024', department: 'Software Engineering', studentCount: 34),
      const Cohort(code: 'SE-25', title: 'Software Engineering 2025', department: 'Software Engineering', studentCount: 38),
      const Cohort(code: 'CS-24', title: 'Computer Science 2024', department: 'Computer Science', studentCount: 32),
      const Cohort(code: 'AI-24', title: 'Artificial Intelligence 2024', department: 'AI & Data Science', studentCount: 28),
    ];

    _rooms = [
      const CampusRoom(
        roomNumber: 'Room 305',
        building: 'Main Academic Block',
        floor: 3,
        wing: 'East Wing',
        landmarks: 'Take elevator near Central Lobby to 3rd floor, turn right past CS Lab.',
      ),
      const CampusRoom(
        roomNumber: 'Room 214',
        building: 'Main Academic Block',
        floor: 2,
        wing: 'North Wing',
        landmarks: 'Second floor opposite the Database Systems seminar room.',
      ),
      const CampusRoom(
        roomNumber: 'Room 410',
        building: 'Innovation Wing',
        floor: 4,
        wing: 'West Wing',
        landmarks: 'Fourth floor next to the Algorithms & Competitive Programming hub.',
      ),
      const CampusRoom(
        roomNumber: 'Room 118',
        building: 'Design & Media Block',
        floor: 1,
        wing: 'South Wing',
        landmarks: 'Ground floor near the student coworking atrium.',
      ),
      const CampusRoom(
        roomNumber: 'Room 322',
        building: 'AI Research Center',
        floor: 3,
        wing: 'North Wing',
        landmarks: 'Third floor past the Robotics studio.',
      ),
      const CampusRoom(
        roomNumber: 'Room 204',
        building: 'Main Academic Block',
        floor: 2,
        wing: 'West Wing',
        landmarks: 'Second floor beside the Dean office.',
      ),
      const CampusRoom(
        roomNumber: 'Atrium Study Lounge',
        building: 'Main Academic Block',
        floor: 1,
        wing: 'Central Atrium',
        landmarks: 'Ground floor main entrance, open tables beside the campus coffee bar.',
      ),
      const CampusRoom(
        roomNumber: 'Collaboration Pod A',
        building: 'Innovation Wing',
        floor: 2,
        wing: 'East Wing',
        landmarks: 'Second floor glass pod near the Robotics & Hackathon open zone.',
      ),
      const CampusRoom(
        roomNumber: 'AI Commons Hub',
        building: 'AI Research Center',
        floor: 1,
        wing: 'South Wing',
        landmarks: 'Ground floor shared student-faculty meetup tables opposite Reception.',
      ),
    ];

    _instructors = [
      const Instructor(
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
      const Instructor(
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
      const Instructor(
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
      const Instructor(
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
      const Instructor(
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
      const Instructor(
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
    final startHours = <String, int>{
      'inst_karimov': 14,
      'inst_rashidova': 10,
      'inst_yusupov': 15,
      'inst_aliyeva': 11,
      'inst_tursunov': 16,
      'inst_kadirova': 13,
    };

    _slots = [];
    String? karimovSlot0;
    String? karimovSlot1;
    String? rashidovaSlot2;

    for (final inst in _instructors) {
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

          _slots.add(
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

    _bookings = [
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

    _requests = [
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

    _reminders = [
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

    _notifications = [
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

    _notes = {
      'bk_seed_3': MeetingNote(
        id: 'note_seed_1',
        bookingId: 'bk_seed_3',
        content: 'Confirmed O((V + E) log V) complexity with binary heap adjacency list.',
        actionItems: 'Rewrite Lab 6 test case #4 before Friday.',
        updatedAt: now.subtract(const Duration(days: 1)).toIso8601String(),
      ),
    };

    _reviews = [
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

    _aiHistory = [];
    _favorites = {'inst_karimov', 'inst_tursunov'};
    await _persist();
  }

  @override
  Future<List<Cohort>> getCohorts() async => List.unmodifiable(_cohorts);

  @override
  Future<List<CampusRoom>> getRooms() async => List.unmodifiable(_rooms);

  @override
  Future<CampusRoom?> getRoom(String roomNumber) async {
    return _rooms.where((r) => r.roomNumber == roomNumber).firstOrNull;
  }

  @override
  Future<List<Instructor>> getInstructors({String? cohort, String? search, String? department}) async {
    return _instructors.where((inst) {
      if (cohort != null && cohort.isNotEmpty && cohort != 'All' && !inst.cohorts.contains(cohort)) {
        return false;
      }
      if (department != null && department.isNotEmpty && department != 'All' && inst.department != department) {
        return false;
      }
      if (search != null && search.trim().isNotEmpty) {
        final q = search.trim().toLowerCase();
        if (!inst.name.toLowerCase().contains(q) &&
            !inst.subject.toLowerCase().contains(q) &&
            !inst.room.toLowerCase().contains(q)) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  @override
  Future<Instructor?> getInstructor(String id) async {
    return _instructors.where((i) => i.id == id).firstOrNull;
  }

  @override
  Future<List<OfficeSlot>> getInstructorSlots(String instructorId, {String? date}) async {
    return _slots.where((s) {
      if (s.instructorId != instructorId) return false;
      if (date != null && date.isNotEmpty && s.date != date) return false;
      return true;
    }).toList();
  }

  @override
  Future<List<OfficeSlot>> getTodayFreeSlots({String? date}) async {
    final targetDate = date ?? DateTimeUtils.formatIsoDate(DateTime.now());
    return _slots.where((s) => s.date == targetDate && !s.isBooked).toList();
  }

  @override
  Future<List<Booking>> getBookings() async => List.unmodifiable(_bookings);

  @override
  Future<Booking> createBooking(Booking booking) async {
    for (final slotId in booking.slotIds) {
      final idx = _slots.indexWhere((s) => s.id == slotId);
      if (idx == -1) throw StateError('Slot $slotId not found.');
      if (_slots[idx].isBooked) throw StateError('Slot $slotId is already booked.');
    }
    for (final slotId in booking.slotIds) {
      final idx = _slots.indexWhere((s) => s.id == slotId);
      _slots[idx] = _slots[idx].copyWith(isBooked: true, bookingId: booking.id);
    }
    _bookings = [booking, ..._bookings];
    await _persist();
    return booking;
  }

  @override
  Future<Booking> updateBookingStatus(String bookingId, BookingStatus status, {String? prepNotes}) async {
    final idx = _bookings.indexWhere((b) => b.id == bookingId);
    if (idx == -1) throw StateError('Booking not found.');
    final updated = _bookings[idx].copyWith(status: status, prepNotes: prepNotes);
    _bookings[idx] = updated;
    if (status == BookingStatus.cancelled) {
      for (var i = 0; i < _slots.length; i++) {
        if (_slots[i].bookingId == bookingId) {
          _slots[i] = OfficeSlot(
            id: _slots[i].id,
            instructorId: _slots[i].instructorId,
            date: _slots[i].date,
            startTime: _slots[i].startTime,
            endTime: _slots[i].endTime,
            durationMinutes: _slots[i].durationMinutes,
            isBooked: false,
          );
        }
      }
    }
    await _persist();
    return updated;
  }

  @override
  Future<Booking> rescheduleBooking({required String bookingId, required List<OfficeSlot> newSlots}) async {
    final idx = _bookings.indexWhere((b) => b.id == bookingId);
    if (idx == -1) throw StateError('Booking not found.');
    final summary = OfficeSlot.summarizeSelection(newSlots);
    final newIds = newSlots.map((s) => s.id).toList();
    for (var i = 0; i < _slots.length; i++) {
      if (_slots[i].bookingId == bookingId) {
        _slots[i] = OfficeSlot(
          id: _slots[i].id,
          instructorId: _slots[i].instructorId,
          date: _slots[i].date,
          startTime: _slots[i].startTime,
          endTime: _slots[i].endTime,
          durationMinutes: _slots[i].durationMinutes,
          isBooked: false,
        );
      }
    }
    for (final slotId in newIds) {
      final sIdx = _slots.indexWhere((s) => s.id == slotId);
      if (sIdx != -1) {
        _slots[sIdx] = _slots[sIdx].copyWith(isBooked: true, bookingId: bookingId);
      }
    }
    final updated = _bookings[idx].copyWith(
      slotIds: newIds,
      date: newSlots.first.date,
      startTime: summary.startTime,
      endTime: summary.endTime,
      durationMinutes: summary.durationMinutes,
      status: BookingStatus.confirmed,
    );
    _bookings[idx] = updated;
    await _persist();
    return updated;
  }

  @override
  Future<List<InstructorRequest>> getRequests() async => List.unmodifiable(_requests);

  @override
  Future<InstructorRequest> createRequest(InstructorRequest req) async {
    _requests = [req, ..._requests];
    await _persist();
    return req;
  }

  @override
  Future<InstructorRequest> updateRequestStatus(String id, RequestStatus status, {String? reply}) async {
    final idx = _requests.indexWhere((r) => r.id == id);
    if (idx == -1) throw StateError('Request not found.');
    final updated = _requests[idx].copyWith(status: status, instructorReply: reply);
    _requests[idx] = updated;
    await _persist();
    return updated;
  }

  @override
  Future<List<SlotReminder>> getReminders() async => List.unmodifiable(_reminders);

  @override
  Future<void> upsertReminder(SlotReminder reminder) async {
    final idx = _reminders.indexWhere((r) => r.id == reminder.id);
    if (idx >= 0) {
      _reminders[idx] = reminder;
    } else {
      _reminders = [..._reminders, reminder];
    }
    await _persist();
  }

  @override
  Future<void> deleteReminder(String id) async {
    _reminders = _reminders.where((r) => r.id != id).toList();
    await _persist();
  }

  @override
  Future<List<AppNotification>> getNotifications() async => List.unmodifiable(_notifications);

  @override
  Future<void> insertNotification(AppNotification notification) async {
    _notifications = [notification, ..._notifications];
    await _persist();
  }

  @override
  Future<void> markNotificationRead(String id) async {
    _notifications = _notifications
        .map((n) => n.id == id ? n.copyWith(isRead: true) : n)
        .toList();
    await _persist();
  }

  @override
  Future<void> clearNotifications() async {
    _notifications = [];
    await _persist();
  }

  @override
  Future<MeetingNote?> getMeetingNote(String bookingId) async => _notes[bookingId];

  @override
  Future<void> saveMeetingNote(MeetingNote note) async {
    _notes[note.bookingId] = note;
    await _persist();
  }

  @override
  Future<List<SessionReview>> getReviews() async => List.unmodifiable(_reviews);

  @override
  Future<SessionReview> addReview(SessionReview review) async {
    _reviews = [review, ..._reviews];
    await _persist();
    return review;
  }

  @override
  Future<List<AiSuggestion>> getAiHistory() async => List.unmodifiable(_aiHistory);

  @override
  Future<void> saveAiSuggestion(AiSuggestion suggestion) async {
    _aiHistory = [suggestion, ..._aiHistory];
    await _persist();
  }

  @override
  Future<Set<String>> getFavoriteInstructorIds() async => Set.unmodifiable(_favorites);

  @override
  Future<void> toggleFavorite(String instructorId) async {
    if (_favorites.contains(instructorId)) {
      _favorites.remove(instructorId);
    } else {
      _favorites.add(instructorId);
    }
    await _persist();
  }

  @override
  Future<void> close() async {}

  @override
  Future<List<OfficeSlot>> addProfessorSlots({
    required String instructorId,
    required String date,
    required String startTime,
    required int blocks,
  }) async {
    final created = <OfficeSlot>[];
    final baseMins = DateTimeUtils.toMinutes(startTime);
    for (var i = 0; i < blocks; i++) {
      final s = DateTimeUtils.fromMinutes(baseMins + i * 5);
      final e = DateTimeUtils.fromMinutes(baseMins + (i + 1) * 5);
      final existing = _slots
          .where((sl) => sl.instructorId == instructorId && sl.date == date && sl.startTime == s)
          .firstOrNull;
      if (existing != null) {
        created.add(existing);
        continue;
      }
      final slot = OfficeSlot(
        id: 'slot_prof_${instructorId}_${date.replaceAll('-', '')}_${s.replaceAll(':', '')}',
        instructorId: instructorId,
        date: date,
        startTime: s,
        endTime: e,
      );
      _slots = [..._slots, slot];
      created.add(slot);
    }
    await _persist();
    return created;
  }

  @override
  Future<OfficeSlot> setSlotAvailability({
    required String slotId,
    required bool isBooked,
  }) async {
    final idx = _slots.indexWhere((s) => s.id == slotId);
    if (idx == -1) throw StateError('Slot $slotId not found.');
    final updated = OfficeSlot(
      id: _slots[idx].id,
      instructorId: _slots[idx].instructorId,
      date: _slots[idx].date,
      startTime: _slots[idx].startTime,
      endTime: _slots[idx].endTime,
      durationMinutes: _slots[idx].durationMinutes,
      isBooked: isBooked,
      bookingId: isBooked ? 'prof_blocked' : null,
    );
    _slots[idx] = updated;
    await _persist();
    return updated;
  }

  @override
  Future<Instructor> updateInstructorPresence(String instructorId, String presenceStatus) async {
    final idx = _instructors.indexWhere((i) => i.id == instructorId);
    if (idx == -1) throw StateError('Instructor $instructorId not found.');
    final prev = _instructors[idx];
    final updated = Instructor(
      id: prev.id,
      name: prev.name,
      subject: prev.subject,
      department: prev.department,
      room: prev.room,
      building: prev.building,
      cohorts: prev.cohorts,
      bio: prev.bio,
      officeHoursSummary: prev.officeHoursSummary,
      presenceStatus: presenceStatus,
      rating: prev.rating,
      avgReplyMinutes: prev.avgReplyMinutes,
    );
    _instructors[idx] = updated;
    await _persist();
    return updated;
  }
}
