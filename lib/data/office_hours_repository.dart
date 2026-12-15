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
import 'api_client.dart';
import 'gemini_ai_service.dart';
import 'local_database.dart';

/// Unified repository combining REST API calls (`ApiClient`),
/// persistent SQLite storage (`LocalDatabase`), and AI assistance (`GeminiAiService`).
class OfficeHoursRepository {
  OfficeHoursRepository({
    required this.apiClient,
    required this.localDb,
    required this.aiService,
  });

  final ApiClient apiClient;
  final LocalDatabase localDb;
  final GeminiAiService aiService;

  Future<List<Cohort>> fetchCohorts() async {
    final raw = await apiClient.getJson('/api/cohorts') as List;
    return raw.cast<Map<String, dynamic>>().map(Cohort.fromJson).toList();
  }

  Future<List<CampusRoom>> fetchRooms() async {
    final raw = await apiClient.getJson('/api/rooms') as List;
    return raw.cast<Map<String, dynamic>>().map(CampusRoom.fromJson).toList();
  }

  Future<CampusRoom?> fetchRoom(String roomNumber) async {
    final encoded = Uri.encodeComponent(roomNumber);
    final raw = await apiClient.getJson('/api/rooms/$encoded') as Map<String, dynamic>;
    return CampusRoom.fromJson(raw);
  }

  Future<List<Instructor>> fetchInstructors({
    String? cohort,
    String? search,
    String? department,
  }) async {
    final query = <String, String>{};
    if (cohort != null && cohort.isNotEmpty) query['cohort'] = cohort;
    if (search != null && search.isNotEmpty) query['search'] = search;
    if (department != null && department.isNotEmpty) query['department'] = department;
    final raw = await apiClient.getJson('/api/instructors', query: query) as List;
    return raw.cast<Map<String, dynamic>>().map(Instructor.fromJson).toList();
  }

  Future<Instructor> fetchInstructorById(String id) async {
    final raw = await apiClient.getJson('/api/instructors/$id') as Map<String, dynamic>;
    return Instructor.fromJson(raw);
  }

  Future<List<OfficeSlot>> fetchInstructorSlots(String instructorId, {String? date}) async {
    final query = <String, String>{};
    if (date != null && date.isNotEmpty) query['date'] = date;
    final raw = await apiClient.getJson('/api/instructors/$instructorId/slots', query: query) as List;
    return raw.cast<Map<String, dynamic>>().map(OfficeSlot.fromJson).toList();
  }

  Future<List<OfficeSlot>> fetchTodayFreeSlots({String? date}) async {
    final query = <String, String>{};
    if (date != null && date.isNotEmpty) query['date'] = date;
    final raw = await apiClient.getJson('/api/slots/today', query: query) as List;
    return raw.cast<Map<String, dynamic>>().map(OfficeSlot.fromJson).toList();
  }

  Future<List<OfficeSlot>> addProfessorSlots({
    required String instructorId,
    required String date,
    required String startTime,
    required int blocks,
  }) async {
    final raw = await apiClient.postJson(
      '/api/instructors/$instructorId/slots',
      {'date': date, 'start_time': startTime, 'blocks': blocks},
    ) as List;
    return raw.cast<Map<String, dynamic>>().map(OfficeSlot.fromJson).toList();
  }

  Future<OfficeSlot> setSlotAvailability({
    required String slotId,
    required bool isBooked,
  }) async {
    final raw = await apiClient.patchJson(
      '/api/slots/$slotId',
      {'is_booked': isBooked},
    ) as Map<String, dynamic>;
    return OfficeSlot.fromJson(raw);
  }

  Future<Instructor> updateInstructorPresence(String instructorId, String presenceStatus) async {
    final raw = await apiClient.patchJson(
      '/api/instructors/$instructorId/presence',
      {'presence_status': presenceStatus},
    ) as Map<String, dynamic>;
    return Instructor.fromJson(raw);
  }

  Future<List<Booking>> fetchBookings() async {
    final raw = await apiClient.getJson('/api/bookings') as List;
    return raw.cast<Map<String, dynamic>>().map(Booking.fromJson).toList();
  }

  Future<Booking> createBooking(Booking booking) async {
    final raw = await apiClient.postJson('/api/bookings', booking.toJson()) as Map<String, dynamic>;
    final saved = Booking.fromJson(raw);
    await localDb.insertNotification(
      AppNotification(
        id: 'notif_${DateTime.now().millisecondsSinceEpoch}',
        title: 'Slot Booked · ${saved.instructorName}',
        body: '${saved.durationMinutes}-min slot on ${saved.date} (${saved.timeRange}) in ${saved.room}.',
        category: 'booking',
        createdAt: DateTime.now().toIso8601String(),
        isRead: false,
        relatedRoute: '/bookings/${saved.id}',
      ),
    );
    return saved;
  }

  Future<Booking> updateBookingStatus(
    String bookingId,
    BookingStatus status, {
    String? prepNotes,
  }) async {
    final raw = await apiClient.patchJson(
      '/api/bookings/$bookingId',
      {'status': status.value, 'prep_notes': ?prepNotes},
    ) as Map<String, dynamic>;
    return Booking.fromJson(raw);
  }

  Future<Booking> rescheduleBooking({
    required String bookingId,
    required List<OfficeSlot> newSlots,
  }) async {
    final raw = await apiClient.patchJson(
      '/api/bookings/$bookingId/reschedule',
      {'slots': newSlots.map((s) => s.toJson()).toList()},
    ) as Map<String, dynamic>;
    return Booking.fromJson(raw);
  }

  Future<List<InstructorRequest>> fetchRequests() async {
    final raw = await apiClient.getJson('/api/requests') as List;
    return raw.cast<Map<String, dynamic>>().map(InstructorRequest.fromJson).toList();
  }

  Future<InstructorRequest> createRequest(InstructorRequest request) async {
    final raw = await apiClient.postJson('/api/requests', request.toJson()) as Map<String, dynamic>;
    final saved = InstructorRequest.fromJson(raw);
    await localDb.insertNotification(
      AppNotification(
        id: 'notif_${DateTime.now().millisecondsSinceEpoch}',
        title: 'Request Sent · ${saved.instructorName}',
        body: 'Requested ${saved.durationMinutes}-min slot on ${saved.preferredDate} at ${saved.preferredTime}.',
        category: 'request',
        createdAt: DateTime.now().toIso8601String(),
        isRead: false,
        relatedRoute: '/requests/${saved.id}',
      ),
    );
    return saved;
  }

  Future<InstructorRequest> updateRequestStatus(String id, RequestStatus status, {String? reply}) async {
    final raw = await apiClient.patchJson(
      '/api/requests/$id',
      {'status': status.value, 'instructor_reply': ?reply},
    ) as Map<String, dynamic>;
    return InstructorRequest.fromJson(raw);
  }

  Future<List<SessionReview>> fetchReviews() async {
    final raw = await apiClient.getJson('/api/reviews') as List;
    return raw.cast<Map<String, dynamic>>().map(SessionReview.fromJson).toList();
  }

  Future<SessionReview> addReview(SessionReview review) async {
    final raw = await apiClient.postJson('/api/reviews', review.toJson()) as Map<String, dynamic>;
    return SessionReview.fromJson(raw);
  }

  // --- Direct local SQLite features ---

  Future<List<SlotReminder>> getReminders() => localDb.getReminders();
  Future<void> saveReminder(SlotReminder reminder) => localDb.upsertReminder(reminder);
  Future<void> deleteReminder(String id) => localDb.deleteReminder(id);

  Future<List<AppNotification>> getNotifications() => localDb.getNotifications();
  Future<void> markNotificationRead(String id) => localDb.markNotificationRead(id);
  Future<void> clearNotifications() => localDb.clearNotifications();

  Future<MeetingNote?> getMeetingNote(String bookingId) => localDb.getMeetingNote(bookingId);
  Future<void> saveMeetingNote(MeetingNote note) => localDb.saveMeetingNote(note);

  Future<Set<String>> getFavoriteIds() => localDb.getFavoriteInstructorIds();
  Future<void> toggleFavorite(String instructorId) => localDb.toggleFavorite(instructorId);

  Future<List<AiSuggestion>> getAiHistory() => localDb.getAiHistory();

  Future<AiSuggestion> generateAiAdvice({
    required String prompt,
    int? preferredMinutes,
  }) async {
    final instructors = await fetchInstructors();
    final suggestion = await aiService.generateSuggestion(
      prompt: prompt,
      instructors: instructors,
      preferredMinutes: preferredMinutes,
    );
    await localDb.saveAiSuggestion(suggestion);
    return suggestion;
  }
}
