import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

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

/// Persistent SQLite database (`sqflite` on mobile, `sqflite_common_ffi` on desktop/tests).
class LocalDatabase implements LocalDatabaseStore {
  LocalDatabase._(this.db);

  final Database db;
  static bool _ffiInitialized = false;

  static void _initFfiIfNeeded({bool inMemory = false}) {
    if (!Platform.isAndroid && !Platform.isIOS) {
      if (!_ffiInitialized) {
        sqfliteFfiInit();
        _ffiInitialized = true;
      }
      databaseFactory = inMemory ? databaseFactoryFfiNoIsolate : databaseFactoryFfi;
    }
  }

  /// Opens the persistent database (or in-memory DB when [inMemory] is true).
  static Future<LocalDatabase> open({
    bool inMemory = false,
    SharedPreferences? prefs,
  }) async {
    _initFfiIfNeeded(inMemory: inMemory);
    final String path;
    if (inMemory) {
      path = inMemoryDatabasePath;
    } else {
      final dbDir = await getDatabasesPath();
      path = p.join(dbDir, 'office_hours_kiwi.db');
    }

    final database = await openDatabase(
      path,
      version: 1,
      singleInstance: !inMemory,
      onCreate: (db, version) async {
        await _createTables(db);
      },
    );

    final instance = LocalDatabase._(database);
    await instance.seedIfEmpty();
    return instance;
  }

  static Future<void> _createTables(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS cohorts (
        code TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        department TEXT NOT NULL,
        student_count INTEGER NOT NULL
      );
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS campus_rooms (
        room_number TEXT PRIMARY KEY,
        building TEXT NOT NULL,
        floor INTEGER NOT NULL,
        wing TEXT NOT NULL,
        landmarks TEXT NOT NULL
      );
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS instructors (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        subject TEXT NOT NULL,
        department TEXT NOT NULL,
        room TEXT NOT NULL,
        building TEXT NOT NULL,
        cohorts_json TEXT NOT NULL,
        bio TEXT NOT NULL,
        office_hours_summary TEXT NOT NULL,
        presence_status TEXT NOT NULL,
        rating REAL NOT NULL,
        avg_reply_minutes INTEGER NOT NULL
      );
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS slots (
        id TEXT PRIMARY KEY,
        instructor_id TEXT NOT NULL,
        date TEXT NOT NULL,
        start_time TEXT NOT NULL,
        end_time TEXT NOT NULL,
        duration_minutes INTEGER NOT NULL,
        is_booked INTEGER NOT NULL DEFAULT 0,
        booking_id TEXT
      );
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS bookings (
        id TEXT PRIMARY KEY,
        instructor_id TEXT NOT NULL,
        instructor_name TEXT NOT NULL,
        room TEXT NOT NULL,
        slot_ids_json TEXT NOT NULL,
        date TEXT NOT NULL,
        start_time TEXT NOT NULL,
        end_time TEXT NOT NULL,
        duration_minutes INTEGER NOT NULL,
        topic_category TEXT NOT NULL,
        reason TEXT NOT NULL,
        prep_notes TEXT NOT NULL,
        status TEXT NOT NULL,
        created_at TEXT NOT NULL
      );
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS instructor_requests (
        id TEXT PRIMARY KEY,
        instructor_id TEXT NOT NULL,
        instructor_name TEXT NOT NULL,
        preferred_date TEXT NOT NULL,
        preferred_time TEXT NOT NULL,
        duration_minutes INTEGER NOT NULL,
        reason TEXT NOT NULL,
        status TEXT NOT NULL,
        instructor_reply TEXT NOT NULL,
        created_at TEXT NOT NULL
      );
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS reminders (
        id TEXT PRIMARY KEY,
        booking_id TEXT,
        title TEXT NOT NULL,
        instructor_name TEXT NOT NULL,
        date TEXT NOT NULL,
        time TEXT NOT NULL,
        minutes_before INTEGER NOT NULL,
        is_enabled INTEGER NOT NULL,
        note TEXT NOT NULL
      );
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS notifications (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        body TEXT NOT NULL,
        category TEXT NOT NULL,
        created_at TEXT NOT NULL,
        is_read INTEGER NOT NULL,
        related_route TEXT
      );
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS meeting_notes (
        id TEXT PRIMARY KEY,
        booking_id TEXT UNIQUE NOT NULL,
        content TEXT NOT NULL,
        action_items TEXT NOT NULL,
        updated_at TEXT NOT NULL
      );
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS reviews (
        id TEXT PRIMARY KEY,
        instructor_id TEXT NOT NULL,
        booking_id TEXT NOT NULL,
        rating INTEGER NOT NULL,
        comment TEXT NOT NULL,
        helpful_tag TEXT NOT NULL,
        created_at TEXT NOT NULL
      );
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS ai_suggestions (
        id TEXT PRIMARY KEY,
        prompt TEXT NOT NULL,
        recommended_instructor_id TEXT NOT NULL,
        recommended_instructor_name TEXT NOT NULL,
        recommended_duration_minutes INTEGER NOT NULL,
        generated_reason TEXT NOT NULL,
        talking_points_json TEXT NOT NULL,
        source TEXT NOT NULL,
        created_at TEXT NOT NULL
      );
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS favorites (
        instructor_id TEXT PRIMARY KEY
      );
    ''');
  }

  /// Seeds realistic midterm + final data if the database has no instructors yet.
  Future<void> seedIfEmpty() async {
    final existing = await db.rawQuery('SELECT COUNT(*) AS cnt FROM instructors');
    final count = (existing.first['cnt'] as int?) ?? 0;
    if (count > 0) return;

    await _insertSeedData();
  }

  /// Wipes and re-seeds the local database (callable from Settings).
  @override
  Future<void> resetAndReseed() async {
    const tables = [
      'favorites',
      'ai_suggestions',
      'reviews',
      'meeting_notes',
      'notifications',
      'reminders',
      'instructor_requests',
      'bookings',
      'slots',
      'instructors',
      'campus_rooms',
      'cohorts',
    ];
    for (final t in tables) {
      await db.delete(t);
    }
    await _insertSeedData();
  }

  Future<void> _insertSeedData() async {
    final batch = db.batch();

    final cohorts = [
      const Cohort(code: 'SE-24', title: 'Software Engineering 2024', department: 'Software Engineering', studentCount: 34),
      const Cohort(code: 'SE-25', title: 'Software Engineering 2025', department: 'Software Engineering', studentCount: 38),
      const Cohort(code: 'CS-24', title: 'Computer Science 2024', department: 'Computer Science', studentCount: 32),
      const Cohort(code: 'AI-24', title: 'Artificial Intelligence 2024', department: 'AI & Data Science', studentCount: 28),
    ];
    for (final c in cohorts) {
      batch.insert('cohorts', c.toJson());
    }

    final rooms = [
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
    for (final r in rooms) {
      batch.insert('campus_rooms', r.toJson());
    }

    final instructors = [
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

    for (final inst in instructors) {
      batch.insert('instructors', {
        'id': inst.id,
        'name': inst.name,
        'subject': inst.subject,
        'department': inst.department,
        'room': inst.room,
        'building': inst.building,
        'cohorts_json': jsonEncode(inst.cohorts),
        'bio': inst.bio,
        'office_hours_summary': inst.officeHoursSummary,
        'presence_status': inst.presenceStatus,
        'rating': inst.rating,
        'avg_reply_minutes': inst.avgReplyMinutes,
      });
    }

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
          var isBooked = 0;
          String? bookingId;
          if (inst.id == 'inst_karimov' && dayIdx == 0 && (step == 0 || step == 1)) {
            isBooked = 1;
            bookingId = 'bk_seed_1';
            if (step == 0) karimovSlot0 = slotId;
            if (step == 1) karimovSlot1 = slotId;
          } else if (inst.id == 'inst_rashidova' && dayIdx == 1 && step == 2) {
            isBooked = 1;
            bookingId = 'bk_seed_2';
            rashidovaSlot2 = slotId;
          } else if (inst.id == 'inst_yusupov' && dayIdx == 0 && step == 5) {
            isBooked = 1;
            bookingId = 'bk_seed_3';
          }

          batch.insert('slots', {
            'id': slotId,
            'instructor_id': inst.id,
            'date': d,
            'start_time': windows[step].$1,
            'end_time': windows[step].$2,
            'duration_minutes': 5,
            'is_booked': isBooked,
            'booking_id': bookingId,
          });
        }
      }
    }

    batch.insert('bookings', {
      'id': 'bk_seed_1',
      'instructor_id': 'inst_karimov',
      'instructor_name': 'Dr. A. Karimov',
      'room': 'Room 305',
      'slot_ids_json': jsonEncode([karimovSlot0 ?? 's1', karimovSlot1 ?? 's2']),
      'date': dates[0],
      'start_time': '14:00',
      'end_time': '14:10',
      'duration_minutes': 10,
      'topic_category': 'Project Scope',
      'reason': 'Review 5-minute slot Riverpod state layout for Team KIWI final app.',
      'prep_notes': 'Bring go_router tree and SQLite ER diagram.',
      'status': 'confirmed',
      'created_at': now.toIso8601String(),
    });
    batch.insert('bookings', {
      'id': 'bk_seed_2',
      'instructor_id': 'inst_rashidova',
      'instructor_name': 'Prof. N. Rashidova',
      'room': 'Room 214',
      'slot_ids_json': jsonEncode([rashidovaSlot2 ?? 's3']),
      'date': dates[1],
      'start_time': '10:10',
      'end_time': '10:15',
      'duration_minutes': 5,
      'topic_category': 'Database Design',
      'reason': 'Check composite index on 5-minute office-hour slots table.',
      'prep_notes': 'Ask about foreign keys in sqflite.',
      'status': 'confirmed',
      'created_at': now.toIso8601String(),
    });
    batch.insert('bookings', {
      'id': 'bk_seed_3',
      'instructor_id': 'inst_yusupov',
      'instructor_name': 'Dr. S. Yusupov',
      'room': 'Room 410',
      'slot_ids_json': jsonEncode(['inst_yusupov_${dates[0]}_5']),
      'date': dates[0],
      'start_time': '15:25',
      'end_time': '15:30',
      'duration_minutes': 5,
      'topic_category': 'Exam Prep',
      'reason': 'Clarify Dijkstra priority queue runtime proof from Lab 6.',
      'prep_notes': 'Reviewed lecture slides 12-15.',
      'status': 'completed',
      'created_at': now.subtract(const Duration(days: 2)).toIso8601String(),
    });

    batch.insert('instructor_requests', {
      'id': 'req_seed_1',
      'instructor_id': 'inst_rashidova',
      'instructor_name': 'Prof. N. Rashidova',
      'preferred_date': dates[2],
      'preferred_time': '11:30',
      'duration_minutes': 10,
      'reason': 'Need extra 10-min feedback on SQLite migration script before demo.',
      'status': 'pending',
      'instructor_reply': '',
      'created_at': now.toIso8601String(),
    });
    batch.insert('instructor_requests', {
      'id': 'req_seed_2',
      'instructor_id': 'inst_yusupov',
      'instructor_name': 'Dr. S. Yusupov',
      'preferred_date': dates[3],
      'preferred_time': '16:15',
      'duration_minutes': 5,
      'reason': 'Quick 5-min check on recursion tree boundary case.',
      'status': 'accepted',
      'instructor_reply': 'Confirmed for Room 410 at 16:15.',
      'created_at': now.subtract(const Duration(days: 1)).toIso8601String(),
    });

    batch.insert('reminders', {
      'id': 'rem_seed_1',
      'booking_id': 'bk_seed_1',
      'title': 'Dr. A. Karimov · 10-min slot',
      'instructor_name': 'Dr. A. Karimov',
      'date': dates[0],
      'time': '14:00',
      'minutes_before': 10,
      'is_enabled': 1,
      'note': 'Head to Room 305 (Main Academic Block, 3rd floor).',
    });

    batch.insert('notifications', {
      'id': 'notif_seed_1',
      'title': 'Booking Confirmed · Dr. A. Karimov',
      'body': 'Your 10-minute slot (${dates[0]} at 14:00–14:10) in Room 305 is confirmed.',
      'category': 'booking',
      'created_at': now.subtract(const Duration(minutes: 40)).toIso8601String(),
      'is_read': 0,
      'related_route': '/bookings/bk_seed_1',
    });
    batch.insert('notifications', {
      'id': 'notif_seed_2',
      'title': 'Request Accepted · Dr. S. Yusupov',
      'body': 'Dr. S. Yusupov accepted your 5-min custom request for 16:15.',
      'category': 'request',
      'created_at': now.subtract(const Duration(hours: 3)).toIso8601String(),
      'is_read': 0,
      'related_route': '/requests/req_seed_2',
    });

    batch.insert('meeting_notes', {
      'id': 'note_seed_1',
      'booking_id': 'bk_seed_3',
      'content': 'Confirmed O((V + E) log V) complexity with binary heap adjacency list.',
      'action_items': 'Rewrite Lab 6 test case #4 before Friday.',
      'updated_at': now.subtract(const Duration(days: 1)).toIso8601String(),
    });

    batch.insert('reviews', {
      'id': 'rev_seed_1',
      'instructor_id': 'inst_yusupov',
      'booking_id': 'bk_seed_3',
      'rating': 5,
      'comment': '5-minute slot was focused and solved my graph question right away!',
      'helpful_tag': '5 min was enough',
      'created_at': now.subtract(const Duration(days: 1)).toIso8601String(),
    });

    batch.insert('favorites', {'instructor_id': 'inst_karimov'});
    batch.insert('favorites', {'instructor_id': 'inst_tursunov'});

    await batch.commit(noResult: true);
  }

  // --- Query & Mutation helpers ---

  @override
  Future<List<Cohort>> getCohorts() async {
    final rows = await db.query('cohorts', orderBy: 'code ASC');
    return rows.map(Cohort.fromJson).toList();
  }

  @override
  Future<List<CampusRoom>> getRooms() async {
    final rows = await db.query('campus_rooms', orderBy: 'building ASC, floor ASC, room_number ASC');
    return rows.map(CampusRoom.fromJson).toList();
  }

  @override
  Future<CampusRoom?> getRoom(String roomNumber) async {
    final rows = await db.query('campus_rooms', where: 'room_number = ?', whereArgs: [roomNumber]);
    if (rows.isEmpty) return null;
    return CampusRoom.fromJson(rows.first);
  }

  @override
  Future<List<Instructor>> getInstructors({String? cohort, String? search, String? department}) async {
    final rows = await db.query('instructors', orderBy: 'name ASC');
    return rows.map(Instructor.fromJson).where((inst) {
      if (cohort != null && cohort.isNotEmpty && cohort != 'All') {
        if (!inst.cohorts.contains(cohort)) return false;
      }
      if (department != null && department.isNotEmpty && department != 'All') {
        if (inst.department != department) return false;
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
    final rows = await db.query('instructors', where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) return null;
    return Instructor.fromJson(rows.first);
  }

  @override
  Future<List<OfficeSlot>> getInstructorSlots(String instructorId, {String? date}) async {
    final rows = date != null && date.isNotEmpty
        ? await db.query(
            'slots',
            where: 'instructor_id = ? AND date = ?',
            whereArgs: [instructorId, date],
            orderBy: 'start_time ASC',
          )
        : await db.query(
            'slots',
            where: 'instructor_id = ?',
            whereArgs: [instructorId],
            orderBy: 'date ASC, start_time ASC',
          );
    return rows.map(OfficeSlot.fromJson).toList();
  }

  @override
  Future<List<OfficeSlot>> getTodayFreeSlots({String? date}) async {
    final targetDate = date ?? DateTimeUtils.formatIsoDate(DateTime.now());
    final rows = await db.query(
      'slots',
      where: 'date = ? AND is_booked = 0',
      whereArgs: [targetDate],
      orderBy: 'start_time ASC',
    );
    return rows.map(OfficeSlot.fromJson).toList();
  }

  @override
  Future<List<Booking>> getBookings() async {
    final rows = await db.query('bookings', orderBy: 'created_at DESC');
    return rows.map(Booking.fromJson).toList();
  }

  @override
  Future<Booking> createBooking(Booking booking) async {
    await db.transaction((txn) async {
      for (final slotId in booking.slotIds) {
        final found = await txn.query('slots', where: 'id = ?', whereArgs: [slotId]);
        if (found.isEmpty) {
          throw StateError('Slot $slotId not found.');
        }
        if ((found.first['is_booked'] as int?) == 1) {
          throw StateError('Slot $slotId is already booked.');
        }
      }

      await txn.insert('bookings', {
        'id': booking.id,
        'instructor_id': booking.instructorId,
        'instructor_name': booking.instructorName,
        'room': booking.room,
        'slot_ids_json': jsonEncode(booking.slotIds),
        'date': booking.date,
        'start_time': booking.startTime,
        'end_time': booking.endTime,
        'duration_minutes': booking.durationMinutes,
        'topic_category': booking.topicCategory,
        'reason': booking.reason,
        'prep_notes': booking.prepNotes,
        'status': booking.status.value,
        'created_at': booking.createdAt,
      });

      for (final slotId in booking.slotIds) {
        await txn.update(
          'slots',
          {'is_booked': 1, 'booking_id': booking.id},
          where: 'id = ?',
          whereArgs: [slotId],
        );
      }
    });
    return booking;
  }

  @override
  Future<Booking> updateBookingStatus(String bookingId, BookingStatus status, {String? prepNotes}) async {
    await db.transaction((txn) async {
      final updates = <String, Object?>{'status': status.value};
      if (prepNotes != null) updates['prep_notes'] = prepNotes;
      await txn.update('bookings', updates, where: 'id = ?', whereArgs: [bookingId]);
      if (status == BookingStatus.cancelled) {
        await txn.update(
          'slots',
          {'is_booked': 0, 'booking_id': null},
          where: 'booking_id = ?',
          whereArgs: [bookingId],
        );
      }
    });
    final rows = await db.query('bookings', where: 'id = ?', whereArgs: [bookingId]);
    return Booking.fromJson(rows.first);
  }

  @override
  Future<Booking> rescheduleBooking({
    required String bookingId,
    required List<OfficeSlot> newSlots,
  }) async {
    final summary = OfficeSlot.summarizeSelection(newSlots);
    final slotIds = newSlots.map((s) => s.id).toList();
    final newDate = newSlots.first.date;

    await db.transaction((txn) async {
      await txn.update(
        'slots',
        {'is_booked': 0, 'booking_id': null},
        where: 'booking_id = ?',
        whereArgs: [bookingId],
      );
      for (final s in slotIds) {
        await txn.update(
          'slots',
          {'is_booked': 1, 'booking_id': bookingId},
          where: 'id = ?',
          whereArgs: [s],
        );
      }
      await txn.update(
        'bookings',
        {
          'slot_ids_json': jsonEncode(slotIds),
          'date': newDate,
          'start_time': summary.startTime,
          'end_time': summary.endTime,
          'duration_minutes': summary.durationMinutes,
          'status': BookingStatus.confirmed.value,
        },
        where: 'id = ?',
        whereArgs: [bookingId],
      );
    });

    final rows = await db.query('bookings', where: 'id = ?', whereArgs: [bookingId]);
    return Booking.fromJson(rows.first);
  }

  @override
  Future<List<InstructorRequest>> getRequests() async {
    final rows = await db.query('instructor_requests', orderBy: 'created_at DESC');
    return rows.map(InstructorRequest.fromJson).toList();
  }

  @override
  Future<InstructorRequest> createRequest(InstructorRequest req) async {
    await db.insert('instructor_requests', req.toJson());
    return req;
  }

  @override
  Future<InstructorRequest> updateRequestStatus(String id, RequestStatus status, {String? reply}) async {
    final updates = <String, Object?>{'status': status.value};
    if (reply != null) updates['instructor_reply'] = reply;
    await db.update('instructor_requests', updates, where: 'id = ?', whereArgs: [id]);
    final rows = await db.query('instructor_requests', where: 'id = ?', whereArgs: [id]);
    return InstructorRequest.fromJson(rows.first);
  }

  @override
  Future<List<SlotReminder>> getReminders() async {
    final rows = await db.query('reminders', orderBy: 'date ASC, time ASC');
    return rows.map(SlotReminder.fromJson).toList();
  }

  @override
  Future<void> upsertReminder(SlotReminder reminder) async {
    await db.insert(
      'reminders',
      reminder.toJson(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> deleteReminder(String id) async {
    await db.delete('reminders', where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<List<AppNotification>> getNotifications() async {
    final rows = await db.query('notifications', orderBy: 'created_at DESC');
    return rows.map(AppNotification.fromJson).toList();
  }

  @override
  Future<void> insertNotification(AppNotification notification) async {
    await db.insert('notifications', notification.toJson(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  @override
  Future<void> markNotificationRead(String id) async {
    await db.update('notifications', {'is_read': 1}, where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<void> clearNotifications() async {
    await db.delete('notifications');
  }

  @override
  Future<MeetingNote?> getMeetingNote(String bookingId) async {
    final rows = await db.query('meeting_notes', where: 'booking_id = ?', whereArgs: [bookingId]);
    if (rows.isEmpty) return null;
    return MeetingNote.fromJson(rows.first);
  }

  @override
  Future<void> saveMeetingNote(MeetingNote note) async {
    await db.insert('meeting_notes', note.toJson(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  @override
  Future<List<SessionReview>> getReviews() async {
    final rows = await db.query('reviews', orderBy: 'created_at DESC');
    return rows.map(SessionReview.fromJson).toList();
  }

  @override
  Future<SessionReview> addReview(SessionReview review) async {
    await db.insert('reviews', review.toJson(), conflictAlgorithm: ConflictAlgorithm.replace);
    return review;
  }

  @override
  Future<List<AiSuggestion>> getAiHistory() async {
    final rows = await db.query('ai_suggestions', orderBy: 'created_at DESC');
    return rows.map(AiSuggestion.fromJson).toList();
  }

  @override
  Future<void> saveAiSuggestion(AiSuggestion suggestion) async {
    await db.insert(
      'ai_suggestions',
      {
        'id': suggestion.id,
        'prompt': suggestion.prompt,
        'recommended_instructor_id': suggestion.recommendedInstructorId,
        'recommended_instructor_name': suggestion.recommendedInstructorName,
        'recommended_duration_minutes': suggestion.recommendedDurationMinutes,
        'generated_reason': suggestion.generatedReason,
        'talking_points_json': jsonEncode(suggestion.talkingPoints),
        'source': suggestion.source,
        'created_at': suggestion.createdAt,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<Set<String>> getFavoriteInstructorIds() async {
    final rows = await db.query('favorites');
    return rows.map((r) => r['instructor_id'] as String).toSet();
  }

  @override
  Future<void> toggleFavorite(String instructorId) async {
    final rows = await db.query('favorites', where: 'instructor_id = ?', whereArgs: [instructorId]);
    if (rows.isEmpty) {
      await db.insert('favorites', {'instructor_id': instructorId});
    } else {
      await db.delete('favorites', where: 'instructor_id = ?', whereArgs: [instructorId]);
    }
  }

  @override
  Future<void> close() async => db.close();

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
      final existing = await db.query(
        'slots',
        where: 'instructor_id = ? AND date = ? AND start_time = ?',
        whereArgs: [instructorId, date, s],
      );
      if (existing.isNotEmpty) {
        created.add(OfficeSlot.fromJson(existing.first));
        continue;
      }
      final slot = OfficeSlot(
        id: 'slot_prof_${instructorId}_${date.replaceAll('-', '')}_${s.replaceAll(':', '')}',
        instructorId: instructorId,
        date: date,
        startTime: s,
        endTime: e,
      );
      await db.insert('slots', slot.toJson(), conflictAlgorithm: ConflictAlgorithm.ignore);
      created.add(slot);
    }
    return created;
  }

  @override
  Future<OfficeSlot> setSlotAvailability({
    required String slotId,
    required bool isBooked,
  }) async {
    await db.update(
      'slots',
      {'is_booked': isBooked ? 1 : 0, 'booking_id': isBooked ? 'prof_blocked' : null},
      where: 'id = ?',
      whereArgs: [slotId],
    );
    final rows = await db.query('slots', where: 'id = ?', whereArgs: [slotId]);
    if (rows.isEmpty) throw StateError('Slot $slotId not found.');
    return OfficeSlot.fromJson(rows.first);
  }

  @override
  Future<Instructor> updateInstructorPresence(String instructorId, String presenceStatus) async {
    await db.update(
      'instructors',
      {'presence_status': presenceStatus},
      where: 'id = ?',
      whereArgs: [instructorId],
    );
    final updated = await getInstructor(instructorId);
    if (updated == null) throw StateError('Instructor $instructorId not found.');
    return updated;
  }
}
