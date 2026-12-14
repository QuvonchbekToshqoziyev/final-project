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

/// Platform-neutral persistence contract implemented by SQLite (IO) and browser storage (Web).
abstract class LocalDatabaseStore {
  Future<void> resetAndReseed();

  Future<List<Cohort>> getCohorts();
  Future<List<CampusRoom>> getRooms();
  Future<CampusRoom?> getRoom(String roomNumber);
  Future<List<Instructor>> getInstructors({String? cohort, String? search, String? department});
  Future<Instructor?> getInstructor(String id);
  Future<List<OfficeSlot>> getInstructorSlots(String instructorId, {String? date});
  Future<List<OfficeSlot>> getTodayFreeSlots({String? date});
  Future<List<OfficeSlot>> addProfessorSlots({
    required String instructorId,
    required String date,
    required String startTime,
    required int blocks,
  });
  Future<OfficeSlot> setSlotAvailability({required String slotId, required bool isBooked});
  Future<Instructor> updateInstructorPresence(String instructorId, String presenceStatus);

  Future<List<Booking>> getBookings();
  Future<Booking> createBooking(Booking booking);
  Future<Booking> updateBookingStatus(String bookingId, BookingStatus status, {String? prepNotes});
  Future<Booking> rescheduleBooking({required String bookingId, required List<OfficeSlot> newSlots});

  Future<List<InstructorRequest>> getRequests();
  Future<InstructorRequest> createRequest(InstructorRequest req);
  Future<InstructorRequest> updateRequestStatus(String id, RequestStatus status, {String? reply});

  Future<List<SlotReminder>> getReminders();
  Future<void> upsertReminder(SlotReminder reminder);
  Future<void> deleteReminder(String id);

  Future<List<AppNotification>> getNotifications();
  Future<void> insertNotification(AppNotification notification);
  Future<void> markNotificationRead(String id);
  Future<void> clearNotifications();

  Future<MeetingNote?> getMeetingNote(String bookingId);
  Future<void> saveMeetingNote(MeetingNote note);

  Future<List<SessionReview>> getReviews();
  Future<SessionReview> addReview(SessionReview review);

  Future<List<AiSuggestion>> getAiHistory();
  Future<void> saveAiSuggestion(AiSuggestion suggestion);

  Future<Set<String>> getFavoriteInstructorIds();
  Future<void> toggleFavorite(String instructorId);

  Future<void> close();
}
