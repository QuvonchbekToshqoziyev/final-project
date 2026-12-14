import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_theme.dart';
import '../../core/date_time_utils.dart';
import '../../state/professor_provider.dart';
import '../../state/slots_provider.dart';
import '../../widgets/async_state_view.dart';
import '../../widgets/kiwi_app_bar.dart';

/// Screen 40: Professor office-hours manager to publish new 5-min blocks or toggle slots open/blocked.
class ProfessorHoursScreen extends ConsumerStatefulWidget {
  const ProfessorHoursScreen({super.key});

  @override
  ConsumerState<ProfessorHoursScreen> createState() => _ProfessorHoursScreenState();
}

class _ProfessorHoursScreenState extends ConsumerState<ProfessorHoursScreen> {
  String? _selectedDate;
  String _newStartTime = '16:00';
  int _newBlockCount = 6; // 30 minutes default

  Future<void> _pickStartTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 16, minute: 0),
    );
    if (picked == null) return;
    final hh = picked.hour.toString().padLeft(2, '0');
    final mm = ((picked.minute ~/ 5) * 5).toString().padLeft(2, '0');
    setState(() => _newStartTime = '$hh:$mm');
  }

  @override
  Widget build(BuildContext context) {
    final profId = ref.watch(selectedProfessorIdProvider);
    final slotsAsync = ref.watch(instructorSlotsProvider(profId));
    final busy = ref.watch(professorActionsProvider);

    return Scaffold(
      appBar: KiwiAppBar(title: 'Manage Office Hours'),
      body: AsyncStateView(
        value: slotsAsync,
        onRetry: () => ref.invalidate(instructorSlotsProvider(profId)),
        builder: (allSlots) {
          final dates = allSlots.map((s) => s.date).toSet().toList()..sort();
          final today = DateTimeUtils.formatIsoDate(DateTime.now());
          if (!dates.contains(today)) dates.insert(0, today);
          final activeDate = _selectedDate ?? dates.first;
          final daySlots = allSlots.where((s) => s.date == activeDate).toList();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Publish New 5-Min Availability Window',
                        style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          OutlinedButton.icon(
                            onPressed: _pickStartTime,
                            icon: const Icon(Icons.access_time, size: 18),
                            label: Text('Start: $_newStartTime'),
                          ),
                          for (final blocks in const [3, 6, 12])
                            ChoiceChip(
                              label: Text('${blocks * 5} min'),
                              selected: _newBlockCount == blocks,
                              onSelected: (_) => setState(() => _newBlockCount = blocks),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: busy
                              ? null
                              : () async {
                                  await ref.read(professorActionsProvider.notifier).publishHoursBlock(
                                        instructorId: profId,
                                        date: activeDate,
                                        startTime: _newStartTime,
                                        blocks: _newBlockCount,
                                      );
                                  if (!context.mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Published $_newBlockCount × 5-min slots on ${DateTimeUtils.friendlyDate(activeDate)} from $_newStartTime.',
                                      ),
                                    ),
                                  );
                                },
                          icon: const Icon(Icons.add_circle_outline),
                          label: const Text('Publish Slots'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: dates.map((d) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(DateTimeUtils.friendlyDate(d)),
                        selected: d == activeDate,
                        onSelected: (_) => setState(() => _selectedDate = d),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Tap an open slot to block it, or tap a professor-blocked slot to reopen it.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 10),
              if (daySlots.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('No slots published for this date yet. Use Publish Slots above.'),
                  ),
                )
              else
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 1.7,
                  ),
                  itemCount: daySlots.length,
                  itemBuilder: (context, idx) {
                    final slot = daySlots[idx];
                    final isStudentBooked =
                        slot.isBooked && slot.bookingId != null && slot.bookingId != 'prof_blocked';
                    final isProfBlocked = slot.isBooked && !isStudentBooked;
                    final color = isStudentBooked
                        ? AppTheme.skyAccent
                        : isProfBlocked
                            ? AppTheme.amberWarning
                            : AppTheme.emeraldSuccess;

                    return InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: busy || isStudentBooked
                          ? null
                          : () => ref.read(professorActionsProvider.notifier).toggleSlotBlocked(slot),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: color),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(slot.startTime,
                                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                            Text(
                              isStudentBooked
                                  ? 'Booked'
                                  : isProfBlocked
                                      ? 'Blocked'
                                      : 'Open',
                              style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
            ],
          );
        },
      ),
    );
  }
}
