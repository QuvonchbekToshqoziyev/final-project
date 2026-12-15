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
import 'seed_fixtures.dart';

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
    final seed = SeedFixtures.build();

    for (final c in seed.cohorts) {
      batch.insert('cohorts', c.toJson());
    }
    for (final r in seed.rooms) {
      batch.insert('campus_rooms', r.toJson());
    }
    for (final inst in seed.instructors) {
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
    for (final slot in seed.slots) {
      batch.insert('slots', slot.toJson());
    }
    for (final b in seed.bookings) {
      batch.insert('bookings', {
        'id': b.id,
        'instructor_id': b.instructorId,
        'instructor_name': b.instructorName,
        'room': b.room,
        'slot_ids_json': jsonEncode(b.slotIds),
        'date': b.date,
        'start_time': b.startTime,
        'end_time': b.endTime,
        'duration_minutes': b.durationMinutes,
        'topic_category': b.topicCategory,
        'reason': b.reason,
        'prep_notes': b.prepNotes,
        'status': b.status.value,
        'created_at': b.createdAt,
      });
    }
    for (final req in seed.requests) {
      batch.insert('instructor_requests', req.toJson());
    }
    for (final rem in seed.reminders) {
      batch.insert('reminders', rem.toJson());
    }
    for (final n in seed.notifications) {
      batch.insert('notifications', n.toJson());
    }
    for (final note in seed.notes) {
      batch.insert('meeting_notes', note.toJson());
    }
    for (final rev in seed.reviews) {
      batch.insert('reviews', rev.toJson());
    }
    for (final favId in seed.favorites) {
      batch.insert('favorites', {'instructor_id': favId});
    }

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
