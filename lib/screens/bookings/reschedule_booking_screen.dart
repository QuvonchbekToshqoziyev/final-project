import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/date_time_utils.dart';
import '../../state/bookings_provider.dart';
import '../../state/slots_provider.dart';
import '../../widgets/async_state_view.dart';
import '../../widgets/five_min_slot_tile.dart';
import '../../widgets/kiwi_app_bar.dart';

/// Screen 23: Pick a new free 5-minute slot to reschedule an existing booking.
class RescheduleBookingScreen extends ConsumerStatefulWidget {
  const RescheduleBookingScreen({super.key, required this.bookingId});

  final String bookingId;

  @override
  ConsumerState<RescheduleBookingScreen> createState() => _RescheduleBookingScreenState();
}

class _RescheduleBookingScreenState extends ConsumerState<RescheduleBookingScreen> {
  String? _pickedSlotId;
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final bookings = ref.watch(bookingsProvider).value ?? const [];
    final booking = bookings.where((b) => b.id == widget.bookingId).firstOrNull;
    if (booking == null) {
      return Scaffold(
        appBar: KiwiAppBar(title: 'Reschedule'),
        body: const Center(child: Text('Booking not found.')),
      );
    }

    final slotsAsync = ref.watch(instructorSlotsProvider(booking.instructorId));

    return Scaffold(
      appBar: KiwiAppBar(title: 'Reschedule 5-Min Slot'),
      body: AsyncStateView(
        value: slotsAsync,
        onRetry: () => ref.invalidate(instructorSlotsProvider(booking.instructorId)),
        builder: (slots) {
          final open = slots.where((s) => !s.isBooked).toList();
          if (open.isEmpty) {
            return const Center(child: Text('No other 5-minute slots open right now.'));
          }

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Current: ${DateTimeUtils.friendlyDate(booking.date)} · ${booking.timeRange}\nTap a new 5-minute slot for ${booking.instructorName}:',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 132,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    mainAxisExtent: 60,
                  ),
                  itemCount: open.length,
                  itemBuilder: (context, idx) {
                    final slot = open[idx];
                    return FiveMinSlotTile(
                      slot: slot,
                      isSelected: _pickedSlotId == slot.id,
                      onTap: () => setState(() => _pickedSlotId = slot.id),
                    );
                  },
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _pickedSlotId == null || _busy
                          ? null
                          : () async {
                              setState(() => _busy = true);
                              final chosen = open.firstWhere((s) => s.id == _pickedSlotId);
                              await ref.read(bookingsProvider.notifier).rescheduleBooking(
                                    bookingId: booking.id,
                                    newSlots: [chosen],
                                  );
                              if (!context.mounted) return;
                              context.pop();
                            },
                      child: const Text('Confirm New 5-Min Slot'),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
