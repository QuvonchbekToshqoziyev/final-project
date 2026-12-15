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
import 'seed_fixtures.dart';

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
    final seed = SeedFixtures.build();
    _cohorts = List.of(seed.cohorts);
    _rooms = List.of(seed.rooms);
    _instructors = List.of(seed.instructors);
    _slots = List.of(seed.slots);
    _bookings = List.of(seed.bookings);
    _requests = List.of(seed.requests);
    _reminders = List.of(seed.reminders);
    _notifications = List.of(seed.notifications);
    _notes = {for (final n in seed.notes) n.bookingId: n};
    _reviews = List.of(seed.reviews);
    _aiHistory = [];
    _favorites = Set.of(seed.favorites);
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
