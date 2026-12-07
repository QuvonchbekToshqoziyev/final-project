import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_constants.dart';
import '../../state/instructors_provider.dart';
import '../../state/slots_provider.dart';
import '../../widgets/async_state_view.dart';
import '../../widgets/kiwi_app_bar.dart';

/// Screen 12: Live feed of all free 5-minute slots across campus today.
class TodayFreeSlotsScreen extends ConsumerWidget {
  const TodayFreeSlotsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final slotsAsync = ref.watch(todayFreeSlotsProvider);
    final instructors = ref.watch(allInstructorsProvider).value ?? const [];
    final instMap = {for (final i in instructors) i.id: i};

    return Scaffold(
      appBar: KiwiAppBar(title: 'Today’s Free 5-Min Slots'),
      body: AsyncStateView(
        value: slotsAsync,
        onRetry: () => ref.read(todayFreeSlotsProvider.notifier).refresh(),
        emptyTitle: 'No 5-minute slots remaining today',
        emptySubtitle: 'Send a custom request or check tomorrow’s schedule.',
        builder: (slots) {
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: slots.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, idx) {
              final slot = slots[idx];
              final inst = instMap[slot.instructorId];
              return Card(
                child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.bolt)),
                  title: Text('${slot.timeRange} (5 min) · ${inst?.name ?? slot.instructorId}'),
                  subtitle: Text('${inst?.subject ?? 'Office Hours'} · ${inst?.room ?? 'Campus'}'),
                  trailing: FilledButton(
                    onPressed: () {
                      ref.read(selectedSlotIdsProvider.notifier).setSlots([slot.id]);
                      context.pushNamed(
                        AppRoutes.bookSlot,
                        pathParameters: {
                          'instructorId': slot.instructorId,
                          'slotId': slot.id,
                        },
                      );
                    },
                    child: const Text('Book'),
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
