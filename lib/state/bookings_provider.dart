import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/booking.dart';
import '../models/office_slot.dart';
import 'app_dependencies_provider.dart';
import 'notifications_provider.dart';
import 'slots_provider.dart';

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
    await refresh();
    return updated;
  }
}

final bookingsProvider = AsyncNotifierProvider<BookingsNotifier, List<Booking>>(
  BookingsNotifier.new,
);
