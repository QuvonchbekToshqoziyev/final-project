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
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _DetailTile(
                            icon: Icons.calendar_today_outlined,
                            label: 'Date',
                            value: DateTimeUtils.friendlyDate(booking.date),
                          ),
                          _DetailTile(
                            icon: Icons.schedule,
                            label: 'Window',
                            value: '${booking.timeRange} (${booking.durationMinutes}m)',
                          ),
                          _DetailTile(
                            icon: Icons.meeting_room_outlined,
                            label: 'Room',
                            value: booking.room,
                          ),
                          _DetailTile(
                            icon: Icons.label_outline,
                            label: 'Topic',
                            value: booking.topicCategory,
                          ),
                        ],
                      ),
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
                    avatar: const Icon(Icons.person_outline, size: 16),
                    label: const Text('Instructor Profile'),
                    onPressed: () => context.pushNamed(
                      AppRoutes.instructorDetail,
                      pathParameters: {'instructorId': booking.instructorId},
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
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => context.pushNamed(
                          AppRoutes.rescheduleBooking,
                          pathParameters: {'bookingId': booking.id},
                        ),
                        icon: const Icon(Icons.update),
                        label: const Text('Reschedule'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Theme.of(context).colorScheme.error,
                          side: BorderSide(color: Theme.of(context).colorScheme.error.withValues(alpha: 0.45)),
                        ),
                        onPressed: () => context.pushNamed(
                          AppRoutes.cancelBooking,
                          pathParameters: {'bookingId': booking.id},
                        ),
                        icon: const Icon(Icons.cancel_outlined),
                        label: const Text('Cancel'),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _DetailTile extends StatelessWidget {
  const _DetailTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: scheme.primary),
          const SizedBox(width: 6),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(label, style: TextStyle(fontSize: 10, color: scheme.onSurfaceVariant)),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
