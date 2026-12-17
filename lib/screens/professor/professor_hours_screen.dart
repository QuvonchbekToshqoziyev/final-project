import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_constants.dart';
import '../../core/app_theme.dart';
import '../../core/date_time_utils.dart';
import '../../models/booking.dart';
import '../../models/instructor.dart';
import '../../models/office_slot.dart';
import '../../state/bookings_provider.dart';
import '../../state/instructors_provider.dart';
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

  Future<void> _openSlotSheet({
    required OfficeSlot slot,
    required Instructor? instructor,
    required List<OfficeSlot> daySlots,
    required Booking? existingBooking,
  }) async {
    var guestText = '';
    var channel = 'Email';
    var durationMins = 5;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final isReserved = slot.isBooked && existingBooking != null;
            final isBlocked = slot.isBooked && existingBooking == null;

            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                4,
                20,
                MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${DateTimeUtils.friendlyDate(slot.date)} · ${slot.startTime}–${slot.endTime}',
                      style: Theme.of(ctx).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 8),
                    if (isReserved) ...[
                      Card(
                        color: Theme.of(ctx).colorScheme.primaryContainer,
                        child: ListTile(
                          leading: Icon(
                            Icons.event_busy,
                            color: Theme.of(ctx).colorScheme.onPrimaryContainer,
                          ),
                          title: Text(existingBooking.topicCategory,
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: Theme.of(ctx).colorScheme.onPrimaryContainer,
                              )),
                          subtitle: Text(
                            '${existingBooking.timeRange} · ${existingBooking.reason}',
                            style: TextStyle(color: Theme.of(ctx).colorScheme.onPrimaryContainer),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.tonalIcon(
                          onPressed: () async {
                            Navigator.of(sheetCtx).pop();
                            await ref
                                .read(professorActionsProvider.notifier)
                                .updateAppointmentStatus(existingBooking.id, BookingStatus.cancelled);
                          },
                          icon: const Icon(Icons.lock_open),
                          label: const Text('Release Reservation & Reopen Slot'),
                        ),
                      ),
                    ] else if (isBlocked) ...[
                      const Text('This slot is currently marked busy/unavailable.'),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: () async {
                            Navigator.of(sheetCtx).pop();
                            await ref.read(professorActionsProvider.notifier).toggleSlotBlocked(slot);
                          },
                          icon: const Icon(Icons.check_circle_outline),
                          label: const Text('Reopen 5-Min Slot'),
                        ),
                      ),
                    ] else ...[
                      const Text(
                        'Mark Reserved for Outside-App Student',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        onChanged: (v) => guestText = v,
                        decoration: const InputDecoration(
                          labelText: 'Student Name (optional)',
                          hintText: 'e.g., Azizbek · SE-24',
                          isDense: true,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: ['Email', 'Walk-In', 'Telegram', 'Phone'].map((ch) {
                          return ChoiceChip(
                            label: Text(ch),
                            selected: channel == ch,
                            onSelected: (_) => setSheetState(() => channel = ch),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: AppConstants.slotDurationsMinutes.map((mins) {
                          final ok = findContiguousWindow(daySlots, slot, mins ~/ 5) != null;
                          return ChoiceChip(
                            label: Text('$mins min'),
                            selected: durationMins == mins,
                            onSelected: ok ? (_) => setSheetState(() => durationMins = mins) : null,
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: instructor == null
                                  ? null
                                  : () async {
                                      final chosen = findContiguousWindow(
                                            daySlots,
                                            slot,
                                            durationMins ~/ 5,
                                          ) ??
                                          [slot];
                                      final guest = guestText.trim().isEmpty
                                          ? '$channel Student'
                                          : guestText.trim();
                                      Navigator.of(sheetCtx).pop();
                                      await ref.read(professorActionsProvider.notifier).addExternalAppointment(
                                            instructor: instructor,
                                            chosenSlots: chosen,
                                            guestName: guest,
                                            channel: channel,
                                            notes: 'Marked reserved by professor via $channel',
                                          );
                                    },
                              icon: const Icon(Icons.bookmark_added_outlined),
                              label: const Text('Mark Reserved'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          OutlinedButton(
                            onPressed: () async {
                              Navigator.of(sheetCtx).pop();
                              await ref.read(professorActionsProvider.notifier).toggleSlotBlocked(slot);
                            },
                            child: const Text('Block'),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final profId = ref.watch(selectedProfessorIdProvider);
    final slotsAsync = ref.watch(instructorSlotsProvider(profId));
    final instructor = ref.watch(instructorByIdProvider(profId)).value;
    final bookings = ref.watch(bookingsProvider).value ?? const <Booking>[];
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
              Wrap(
                spacing: 12,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: const [
                  _LegendDot(color: AppTheme.emeraldSuccess, label: 'Open'),
                  _LegendDot(color: AppTheme.skyAccent, label: 'Reserved'),
                  _LegendDot(color: AppTheme.amberWarning, label: 'Blocked'),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Tap any slot to mark reserved (Email / Walk-In) or block/reopen it.',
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
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 132,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    mainAxisExtent: 60,
                  ),
                  itemCount: daySlots.length,
                  itemBuilder: (context, idx) {
                    final slot = daySlots[idx];
                    final linkedBooking = slot.bookingId == null
                        ? null
                        : bookings.where((b) => b.id == slot.bookingId).firstOrNull;
                    final isReserved =
                        slot.isBooked && slot.bookingId != null && slot.bookingId != 'prof_blocked';
                    final isProfBlocked = slot.isBooked && !isReserved;
                    final color = isReserved
                        ? AppTheme.skyAccent
                        : isProfBlocked
                            ? AppTheme.amberWarning
                            : AppTheme.emeraldSuccess;

                    return InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: busy
                          ? null
                          : () => _openSlotSheet(
                                slot: slot,
                                instructor: instructor,
                                daySlots: daySlots,
                                existingBooking: linkedBooking,
                              ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: color),
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(slot.startTime,
                                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                              Text(
                                isReserved
                                    ? 'Reserved'
                                    : isProfBlocked
                                        ? 'Blocked'
                                        : 'Open',
                                style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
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

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
      ],
    );
  }
}
