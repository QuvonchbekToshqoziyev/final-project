import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/date_time_utils.dart';
import '../models/booking.dart';
import '../models/office_slot.dart';
import 'app_dependencies_provider.dart';
import 'notifications_provider.dart';
import 'slots_provider.dart';

/// Returns the first active booking overlapping [date] + [[startTime], [endTime]).
Booking? findBookingConflict(
  List<Booking> bookings, {
  required String date,
  required String startTime,
  required String endTime,
  String? excludeBookingId,
}) {
  final targetStart = DateTimeUtils.toMinutes(startTime);
  final targetEnd = DateTimeUtils.toMinutes(endTime);
  for (final existing in bookings) {
    if (existing.id == excludeBookingId) continue;
    if (existing.status == BookingStatus.cancelled || existing.status == BookingStatus.completed) {
      continue;
    }
    if (existing.date != date) continue;
    final existStart = DateTimeUtils.toMinutes(existing.startTime);
    final existEnd = DateTimeUtils.toMinutes(existing.endTime);
    if (targetStart < existEnd && existStart < targetEnd) {
      return existing;
    }
  }
  return null;
}

class BookingsNotifier extends AsyncNotifier<List<Booking>> {
  @override
  Future<List<Booking>> build() async {
    return ref.watch(repositoryProvider).fetchBookings();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => ref.read(repositoryProvider).fetchBookings());
  }

  Future<Booking> createBooking(Booking booking) async {
    final current = state.value ?? const <Booking>[];
    final conflict = findBookingConflict(
      current,
      date: booking.date,
      startTime: booking.startTime,
      endTime: booking.endTime,
    );
    if (conflict != null) {
      throw StateError(
        'Conflicts with your ${conflict.timeRange} session (${conflict.instructorName}).',
      );
    }
    final saved = await ref.read(repositoryProvider).createBooking(booking);
    ref.invalidate(instructorSlotsProvider(booking.instructorId));
    ref.invalidate(todayFreeSlotsProvider);
    ref.invalidate(notificationsProvider);
    await refresh();
    return saved;
  }

  Future<Booking> updateStatus(String bookingId, BookingStatus status, {String? prepNotes}) async {
    final updated = await ref.read(repositoryProvider).updateBookingStatus(
          bookingId,
          status,
          prepNotes: prepNotes,
        );
    ref.invalidate(instructorSlotsProvider(updated.instructorId));
    ref.invalidate(todayFreeSlotsProvider);
    ref.invalidate(notificationsProvider);
    await refresh();
    return updated;
  }

  Future<Booking> rescheduleBooking({
    required String bookingId,
    required List<OfficeSlot> newSlots,
  }) async {
    final updated = await ref.read(repositoryProvider).rescheduleBooking(
          bookingId: bookingId,
          newSlots: newSlots,
        );
    ref.invalidate(instructorSlotsProvider(updated.instructorId));
    ref.invalidate(todayFreeSlotsProvider);
    ref.invalidate(notificationsProvider);
    await refresh();
    return updated;
  }
}

final bookingsProvider = AsyncNotifierProvider<BookingsNotifier, List<Booking>>(
  BookingsNotifier.new,
);

final nextUpcomingBookingProvider = Provider<Booking?>((ref) {
  final list = ref.watch(bookingsProvider).value ?? const <Booking>[];
  final active = list
      .where((b) => b.status == BookingStatus.confirmed || b.status == BookingStatus.checkedIn)
      .toList()
    ..sort((a, b) {
      final byDate = a.date.compareTo(b.date);
      if (byDate != 0) return byDate;
      return DateTimeUtils.toMinutes(a.startTime).compareTo(DateTimeUtils.toMinutes(b.startTime));
    });
  return active.firstOrNull;
});

final bookingCountsProvider = Provider<({int all, int upcoming, int completed, int cancelled})>((ref) {
  final list = ref.watch(bookingsProvider).value ?? const <Booking>[];
  return (
    all: list.length,
    upcoming: list.where((b) => b.status == BookingStatus.confirmed || b.status == BookingStatus.checkedIn).length,
    completed: list.where((b) => b.status == BookingStatus.completed).length,
    cancelled: list.where((b) => b.status == BookingStatus.cancelled).length,
  );
});
