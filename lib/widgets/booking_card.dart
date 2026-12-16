import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../core/date_time_utils.dart';
import '../models/booking.dart';
import 'status_badge.dart';

/// Card summarizing a booking's instructor, 5-minute window, room, and status.
class BookingCard extends StatelessWidget {
  const BookingCard({
    super.key,
    required this.booking,
    required this.onTap,
  });

  final Booking booking;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isExternal = booking.topicCategory.startsWith('External');
    final accent = isExternal
        ? AppTheme.amberWarning
        : switch (booking.status) {
            BookingStatus.confirmed => AppTheme.emeraldSuccess,
            BookingStatus.checkedIn => AppTheme.skyAccent,
            BookingStatus.completed => AppTheme.indigoSoft,
            BookingStatus.cancelled => AppTheme.crimsonDanger,
          };

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            border: Border(left: BorderSide(color: accent, width: 4)),
          ),
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.schedule, size: 13, color: accent),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              '${booking.timeRange} · ${booking.durationMinutes}m',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: accent),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  StatusBadge.fromStatus(booking.status.value),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                booking.instructorName,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              Text(
                booking.reason,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  _TicketPill(
                    icon: Icons.calendar_today_outlined,
                    label: DateTimeUtils.friendlyDate(booking.date),
                  ),
                  _TicketPill(icon: Icons.meeting_room_outlined, label: booking.room),
                  _TicketPill(icon: Icons.label_outline, label: booking.topicCategory),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TicketPill extends StatelessWidget {
  const _TicketPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: scheme.onSurfaceVariant),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: scheme.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}
