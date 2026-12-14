import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/booking.dart';
import '../models/instructor.dart';
import '../models/instructor_request.dart';
import '../models/office_slot.dart';
import 'app_dependencies_provider.dart';
import 'bookings_provider.dart';
import 'instructors_provider.dart';
import 'requests_provider.dart';
import 'slots_provider.dart';

class SelectedProfessorIdNotifier extends Notifier<String> {
  @override
  String build() => 'inst_karimov';

  void select(String instructorId) => state = instructorId;
}

final selectedProfessorIdProvider = NotifierProvider<SelectedProfessorIdNotifier, String>(
  SelectedProfessorIdNotifier.new,
);

/// Coordinates professor-side actions: publishing/blocking 5-min hours, presence,
/// external walk-in appointments, and managing in-app student bookings/requests.
class ProfessorActionsNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  Future<void> setPresenceStatus({
    required String instructorId,
    required String presenceStatus,
  }) async {
    state = true;
    try {
      await ref.read(repositoryProvider).updateInstructorPresence(instructorId, presenceStatus);
      ref.invalidate(instructorByIdProvider(instructorId));
      ref.invalidate(allInstructorsProvider);
      ref.invalidate(instructorsProvider);
    } finally {
      state = false;
    }
  }

  Future<List<OfficeSlot>> publishHoursBlock({
    required String instructorId,
    required String date,
    required String startTime,
    required int blocks,
  }) async {
    state = true;
    try {
      final created = await ref.read(repositoryProvider).addProfessorSlots(
            instructorId: instructorId,
            date: date,
            startTime: startTime,
            blocks: blocks,
          );
      ref.invalidate(instructorSlotsProvider(instructorId));
      ref.invalidate(todayFreeSlotsProvider);
      return created;
    } finally {
      state = false;
    }
  }

  Future<void> toggleSlotBlocked(OfficeSlot slot) async {
    if (slot.isBooked && slot.bookingId != null && slot.bookingId != 'prof_blocked') {
      throw StateError('Cannot unblock a slot reserved by an active booking.');
    }
    state = true;
    try {
      await ref.read(repositoryProvider).setSlotAvailability(
            slotId: slot.id,
            isBooked: !slot.isBooked,
          );
      ref.invalidate(instructorSlotsProvider(slot.instructorId));
      ref.invalidate(todayFreeSlotsProvider);
    } finally {
      state = false;
    }
  }

  Future<Booking> addExternalAppointment({
    required Instructor instructor,
    required List<OfficeSlot> chosenSlots,
    required String guestName,
    required String channel,
    required String notes,
  }) async {
    state = true;
    try {
      final summary = OfficeSlot.summarizeSelection(chosenSlots);
      final booking = Booking(
        id: 'ext_${DateTime.now().millisecondsSinceEpoch}',
        instructorId: instructor.id,
        instructorName: instructor.name,
        room: instructor.room,
        slotIds: chosenSlots.map((s) => s.id).toList(),
        date: chosenSlots.first.date,
        startTime: summary.startTime,
        endTime: summary.endTime,
        durationMinutes: summary.durationMinutes,
        topicCategory: 'External ($channel)',
        reason: 'Outside-app: $guestName — $notes',
        prepNotes: 'Recorded by ${instructor.name} via $channel',
        status: BookingStatus.confirmed,
        createdAt: DateTime.now().toIso8601String(),
      );
      final saved = await ref.read(bookingsProvider.notifier).createBooking(booking);
      return saved;
    } finally {
      state = false;
    }
  }

  Future<void> updateAppointmentStatus(String bookingId, BookingStatus status) {
    return ref.read(bookingsProvider.notifier).updateStatus(bookingId, status);
  }

  Future<void> replyToRequest({
    required String requestId,
    required RequestStatus status,
    required String reply,
  }) {
    return ref.read(requestsProvider.notifier).updateStatus(requestId, status, reply: reply);
  }
}

final professorActionsProvider = NotifierProvider<ProfessorActionsNotifier, bool>(
  ProfessorActionsNotifier.new,
);
