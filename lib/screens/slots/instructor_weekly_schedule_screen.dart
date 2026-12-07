import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_constants.dart';
import '../../core/date_time_utils.dart';
import '../../models/office_slot.dart';
import '../../state/slots_provider.dart';
import '../../widgets/async_state_view.dart';
import '../../widgets/kiwi_app_bar.dart';

/// Screen 15: Multi-day weekly schedule overview for one instructor.
class InstructorWeeklyScheduleScreen extends ConsumerWidget {
  const InstructorWeeklyScheduleScreen({super.key, required this.instructorId});

  final String instructorId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final slotsAsync = ref.watch(instructorSlotsProvider(instructorId));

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
              final daySlots = grouped[d]!;
              final freeCount = daySlots.where((s) => !s.isBooked).length;
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  title: Text(DateTimeUtils.friendlyDate(d),
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(
                    '$freeCount of ${daySlots.length} five-minute slots open (${daySlots.first.startTime}–${daySlots.last.endTime})',
                  ),
                  trailing: FilledButton.tonal(
                    onPressed: () => context.pushNamed(
                      AppRoutes.fiveMinSlotGrid,
                      pathParameters: {'instructorId': instructorId},
                    ),
                    child: const Text('Pick Slot'),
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
