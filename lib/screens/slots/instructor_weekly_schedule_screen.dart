import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_constants.dart';
import '../../core/app_theme.dart';
import '../../core/date_time_utils.dart';
import '../../models/office_slot.dart';
import '../../state/slots_provider.dart';
import '../../widgets/async_state_view.dart';
import '../../widgets/kiwi_app_bar.dart';

/// Screen 15: Revamped multi-day weekly schedule overview with availability bars & quick-book chips.
class InstructorWeeklyScheduleScreen extends ConsumerWidget {
  const InstructorWeeklyScheduleScreen({super.key, required this.instructorId});

  final String instructorId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final slotsAsync = ref.watch(instructorSlotsProvider(instructorId));
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: KiwiAppBar(title: 'Weekly 5-Min Availability'),
      body: AsyncStateView(
        value: slotsAsync,
        onRetry: () => ref.invalidate(instructorSlotsProvider(instructorId)),
        emptyTitle: 'No schedule published',
        builder: (slots) {
          final grouped = <String, List<OfficeSlot>>{};
          for (final s in slots) {
            grouped.putIfAbsent(s.date, () => []).add(s);
          }
          final dates = grouped.keys.toList()..sort();

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: dates.length,
            itemBuilder: (context, idx) {
              final d = dates[idx];
              final daySlots = grouped[d]!..sort((a, b) => a.startTime.compareTo(b.startTime));
              final openSlots = daySlots.where((s) => !s.isBooked).toList();
              final ratio = daySlots.isEmpty ? 0.0 : openSlots.length / daySlots.length;
              final accent = openSlots.isEmpty ? scheme.outline : AppTheme.emeraldSuccess;

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  DateTimeUtils.friendlyDate(d),
                                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                                ),
                                Text(
                                  '${daySlots.first.startTime}–${daySlots.last.endTime}',
                                  style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: accent.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${openSlots.length}/${daySlots.length} open',
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: accent),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: ratio,
                          minHeight: 7,
                          backgroundColor: scheme.surfaceContainerHighest,
                          valueColor: AlwaysStoppedAnimation<Color>(accent),
                        ),
                      ),
                      const SizedBox(height: 10),
                      if (openSlots.isEmpty)
                        Text('Fully booked for this day.', style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant))
                      else
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            ...openSlots.take(4).map(
                              (slot) => ActionChip(
                                avatar: const Icon(Icons.schedule, size: 14),
                                label: Text(slot.startTime),
                                onPressed: () {
                                  ref.read(selectedSlotIdsProvider.notifier).setSlots([slot.id]);
                                  context.pushNamed(
                                    AppRoutes.bookSlot,
                                    pathParameters: {'instructorId': instructorId, 'slotId': slot.id},
                                  );
                                },
                              ),
                            ),
                            ActionChip(
                              avatar: const Icon(Icons.grid_view_rounded, size: 14),
                              label: const Text('Full Grid'),
                              onPressed: () => context.pushNamed(
                                AppRoutes.fiveMinSlotGrid,
                                pathParameters: {'instructorId': instructorId},
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
