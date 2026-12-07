import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_constants.dart';
import '../../state/instructors_provider.dart';
import '../../state/slots_provider.dart';
import '../../widgets/async_state_view.dart';
import '../../widgets/kiwi_app_bar.dart';

/// Screen 11: Side-by-side comparison of free 5-minute windows across instructors today.
class SlotBlockCompareScreen extends ConsumerWidget {
  const SlotBlockCompareScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final instructorsAsync = ref.watch(allInstructorsProvider);
    final freeSlotsAsync = ref.watch(todayFreeSlotsProvider);

    return Scaffold(
      appBar: KiwiAppBar(title: 'Compare Free 5-Min Windows'),
      body: AsyncStateView(
        value: instructorsAsync,
        onRetry: () => ref.invalidate(allInstructorsProvider),
        builder: (instructors) {
          return AsyncStateView(
            value: freeSlotsAsync,
            onRetry: () => ref.read(todayFreeSlotsProvider.notifier).refresh(),
            emptyTitle: 'No free 5-minute windows today',
            builder: (freeSlots) {
              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: instructors.length,
                itemBuilder: (context, idx) {
                  final inst = instructors[idx];
                  final instSlots = freeSlots.where((s) => s.instructorId == inst.id).toList();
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
                                child: Text(
                                  '${inst.name} (${inst.subject})',
                                  style: const TextStyle(fontWeight: FontWeight.w700),
                                ),
                              ),
                              Text('${instSlots.length} × 5m free'),
                            ],
                          ),
                          const SizedBox(height: 8),
                          if (instSlots.isEmpty)
                            const Text('Fully booked today')
                          else
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: instSlots.take(6).map((slot) {
                                return ActionChip(
                                  label: Text(slot.startTime),
                                  onPressed: () {
                                    ref.read(selectedSlotIdsProvider.notifier).setSlots([slot.id]);
                                    context.pushNamed(
                                      AppRoutes.bookSlot,
                                      pathParameters: {
                                        'instructorId': inst.id,
                                        'slotId': slot.id,
                                      },
                                    );
                                  },
                                );
                              }).toList(),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
