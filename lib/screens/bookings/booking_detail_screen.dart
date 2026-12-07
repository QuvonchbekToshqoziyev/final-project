import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_constants.dart';
import '../../core/date_time_utils.dart';
import '../../models/booking.dart';
import '../../state/bookings_provider.dart';
import '../../widgets/async_state_view.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/kiwi_app_bar.dart';

/// Screen 21: Booking detail screen accepting [bookingId] route parameter,
/// linking to Check-In, Reschedule, Cancel, Meeting Notes, Room Finder, and Review.
class BookingDetailScreen extends ConsumerWidget {
  const BookingDetailScreen({super.key, required this.bookingId});

  final String bookingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookingsAsync = ref.watch(bookingsProvider);

    return Scaffold(
      appBar: KiwiAppBar(title: 'Booking Details'),
      body: AsyncStateView(
        value: bookingsAsync,
        onRetry: () => ref.read(bookingsProvider.notifier).refresh(),
        builder: (list) {
          final booking = list.where((b) => b.id == bookingId).firstOrNull;
          if (booking == null) {
            return const Center(child: Text('Booking not found.'));
          }

          final isActive =
              booking.status == BookingStatus.confirmed || booking.status == BookingStatus.checkedIn;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              booking.instructorName,
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                            ),
                          ),
                          StatusBadge.fromStatus(booking.status.value),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text('Date: ${DateTimeUtils.friendlyDate(booking.date)}'),
                      Text('Time: ${booking.timeRange} (${booking.durationMinutes} min · ${booking.slotCount} × 5m)'),
                      Text('Room: ${booking.room}'),
                      Text('Topic: ${booking.topicCategory}'),
                      const Divider(height: 24),
                      const Text('Reason for meeting', style: TextStyle(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      Text(booking.reason),
                      if (booking.prepNotes.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        const Text('Prep Notes', style: TextStyle(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 4),
                        Text(booking.prepNotes),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ActionChip(
                    avatar: const Icon(Icons.directions, size: 16),
                    label: Text('Directions to ${booking.room}'),
                    onPressed: () => context.pushNamed(
                      AppRoutes.roomFinder,
                      pathParameters: {'roomNumber': booking.room},
                    ),
                  ),
                  ActionChip(
                    avatar: const Icon(Icons.edit_note, size: 16),
                    label: const Text('Meeting Notes'),
                    onPressed: () => context.pushNamed(
                      AppRoutes.meetingNotes,
                      pathParameters: {'bookingId': booking.id},
                    ),
                  ),
                  if (booking.status == BookingStatus.completed)
                    ActionChip(
                      avatar: const Icon(Icons.rate_review_outlined, size: 16),
                      label: const Text('Leave Review'),
                      onPressed: () => context.pushNamed(
                        AppRoutes.sessionReview,
                        pathParameters: {'bookingId': booking.id},
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              if (isActive) ...[
                FilledButton.icon(
                  onPressed: () => context.pushNamed(
                    AppRoutes.bookingCheckIn,
                    pathParameters: {'bookingId': booking.id},
                  ),
                  icon: const Icon(Icons.timer_outlined),
                  label: const Text('Check In & Start 5-Min Timer'),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () => context.pushNamed(
                    AppRoutes.rescheduleBooking,
                    pathParameters: {'bookingId': booking.id},
                  ),
                  icon: const Icon(Icons.update),
                  label: const Text('Reschedule 5-Min Slot'),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
                  onPressed: () => context.pushNamed(
                    AppRoutes.cancelBooking,
                    pathParameters: {'bookingId': booking.id},
                  ),
                  icon: const Icon(Icons.cancel_outlined),
                  label: const Text('Cancel Booking'),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
