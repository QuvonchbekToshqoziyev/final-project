import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_constants.dart';
import '../../core/date_time_utils.dart';
import '../../models/office_slot.dart';
import '../../state/slots_provider.dart';
import '../../widgets/async_state_view.dart';
import '../../widgets/five_min_slot_tile.dart';
import '../../widgets/kiwi_app_bar.dart';

/// Screen 10: Interactive 5-minute slot timeline allowing single (5 min) or
/// consecutive multi-block (10, 15, 20 min) slot selection.
class FiveMinuteSlotGridScreen extends ConsumerStatefulWidget {
  const FiveMinuteSlotGridScreen({super.key, required this.instructorId});

  final String instructorId;

  @override
  ConsumerState<FiveMinuteSlotGridScreen> createState() => _FiveMinuteSlotGridScreenState();
}

class _FiveMinuteSlotGridScreenState extends ConsumerState<FiveMinuteSlotGridScreen> {
  String? _selectedDate;
  int _presetBlocks = 1;
  final Set<String> _pickedIds = <String>{};

  @override
  Widget build(BuildContext context) {
    final slotsAsync = ref.watch(instructorSlotsProvider(widget.instructorId));

    return Scaffold(
      appBar: KiwiAppBar(title: '5-Minute Slot Picker'),
      body: AsyncStateView(
        value: slotsAsync,
        onRetry: () => ref.invalidate(instructorSlotsProvider(widget.instructorId)),
        emptyTitle: 'No 5-minute slots available',
        builder: (allSlots) {
          final dates = allSlots.map((s) => s.date).toSet().toList()..sort();
          final activeDate = _selectedDate ?? (dates.isNotEmpty ? dates.first : '');
          final daySlots = allSlots.where((s) => s.date == activeDate).toList();
          final selectedSlots = daySlots.where((s) => _pickedIds.contains(s.id)).toList();
          final validSelection = selectedSlots.isNotEmpty &&
              selectedSlots.length <= 4 &&
              OfficeSlot.areConsecutive(selectedSlots);

          return Column(
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: dates.map((d) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(DateTimeUtils.friendlyDate(d)),
                        selected: d == activeDate,
                        onSelected: (_) {
                          setState(() {
                            _selectedDate = d;
                            _pickedIds.clear();
                          });
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Text('Duration:', style: Theme.of(context).textTheme.labelMedium),
                    const SizedBox(width: 8),
                    for (final blocks in const [1, 2, 3, 4])
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          label: Text('${blocks * 5}m'),
                          selected: _presetBlocks == blocks,
                          onSelected: (_) => setState(() {
                            _presetBlocks = blocks;
                            _pickedIds.clear();
                          }),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Pick $_presetBlocks × 5-min (${_presetBlocks * 5} min) or tap adjacent blocks (max 20 min).',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 132,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    mainAxisExtent: 60,
                  ),
                  itemCount: daySlots.length,
                  itemBuilder: (context, idx) {
                    final slot = daySlots[idx];
                    final isSelected = _pickedIds.contains(slot.id);
                    return FiveMinSlotTile(
                      slot: slot,
                      isSelected: isSelected,
                      onTap: () {
                        setState(() {
                          if (_presetBlocks > 1) {
                            final window = findContiguousWindow(daySlots, slot, _presetBlocks);
                            if (window == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Need $_presetBlocks consecutive free blocks (${_presetBlocks * 5} min) from ${slot.startTime}.',
                                  ),
                                ),
                              );
                              return;
                            }
                            _pickedIds
                              ..clear()
                              ..addAll(window.map((s) => s.id));
                            return;
                          }
                          if (isSelected) {
                            _pickedIds.remove(slot.id);
                          } else {
                            if (_pickedIds.length >= 4) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Maximum 4 consecutive 5-min blocks (20 min).')),
                              );
                              return;
                            }
                            _pickedIds.add(slot.id);
                          }
                        });
                      },
                    );
                  },
                ),
              ),
              SafeArea(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    border: Border(
                      top: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (selectedSlots.isNotEmpty && !OfficeSlot.areConsecutive(selectedSlots))
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text(
                            'Please select consecutive 5-minute slots.',
                            style: TextStyle(color: Theme.of(context).colorScheme.error),
                          ),
                        ),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: validSelection
                              ? () {
                                  final sorted = [...selectedSlots]
                                    ..sort((a, b) => DateTimeUtils.toMinutes(a.startTime)
                                        .compareTo(DateTimeUtils.toMinutes(b.startTime)));
                                  ref
                                      .read(selectedSlotIdsProvider.notifier)
                                      .setSlots(sorted.map((s) => s.id).toList());
                                  context.pushNamed(
                                    AppRoutes.bookSlot,
                                    pathParameters: {
                                      'instructorId': widget.instructorId,
                                      'slotId': sorted.first.id,
                                    },
                                  );
                                }
                              : null,
                          child: Text(
                            selectedSlots.isEmpty
                                ? 'Select 5-Minute Slot(s)'
                                : validSelection
                                    ? 'Book ${selectedSlots.length * 5} min (${OfficeSlot.summarizeSelection(selectedSlots).startTime}–${OfficeSlot.summarizeSelection(selectedSlots).endTime})'
                                    : 'Select Consecutive Slots',
                          ),
                        ),
                      ),
                    ],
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
