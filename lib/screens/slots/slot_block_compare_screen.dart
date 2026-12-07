import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_constants.dart';
import '../../state/instructors_provider.dart';
import '../../state/slots_provider.dart';
import '../../widgets/async_state_view.dart';
import '../../widgets/kiwi_app_bar.dart';

/// Screen 11: Side-by-side comparison of free 5–15 minute windows across instructors today.
class SlotBlockCompareScreen extends ConsumerStatefulWidget {
  const SlotBlockCompareScreen({super.key});

  @override
  ConsumerState<SlotBlockCompareScreen> createState() => _SlotBlockCompareScreenState();
}

class _SlotBlockCompareScreenState extends ConsumerState<SlotBlockCompareScreen> {
  int _blocks = 1;

  @override
  Widget build(BuildContext context) {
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
              return Column(
                children: [
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                    child: Row(
                      children: [
                        for (final count in const [1, 2, 3])
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text('${count * 5} min window'),
                              selected: _blocks == count,
                              onSelected: (_) => setState(() => _blocks = count),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: instructors.length,
                      itemBuilder: (context, idx) {
                        final inst = instructors[idx];
                        final instSlots = freeSlots.where((s) => s.instructorId == inst.id).toList();
                        final windows = instSlots
                            .map((slot) => findContiguousWindow(instSlots, slot, _blocks))
                            .whereType<List>()
                            .map((w) => w.cast<dynamic>())
                            .toList();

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
                                    Text('${windows.length} × ${_blocks * 5}m'),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                if (windows.isEmpty)
                                  Text('No ${_blocks * 5}-min consecutive window today')
                                else
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 6,
                                    children: windows.take(6).map((win) {
                                      final startSlot = win.first;
                                      return ActionChip(
                                        label: Text('${startSlot.startTime} (${_blocks * 5}m)'),
                                        onPressed: () {
                                          ref
                                              .read(selectedSlotIdsProvider.notifier)
                                              .setSlots([for (final s in win) s.id as String]);
                                          context.pushNamed(
                                            AppRoutes.bookSlot,
                                            pathParameters: {
                                              'instructorId': inst.id,
                                              'slotId': startSlot.id as String,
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
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
