import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_constants.dart';
import '../../core/date_time_utils.dart';
import '../../core/validators.dart';
import '../../models/office_slot.dart';
import '../../state/instructors_provider.dart';
import '../../state/professor_provider.dart';
import '../../state/slots_provider.dart';
import '../../widgets/async_state_view.dart';
import '../../widgets/kiwi_app_bar.dart';

/// Screen 41: Professor form to log an external (walk-in, email, Telegram, phone) appointment
/// and reserve the corresponding 5–20 minute office-hour slots.
class ProfessorExternalBookingScreen extends ConsumerStatefulWidget {
  const ProfessorExternalBookingScreen({super.key});

  @override
  ConsumerState<ProfessorExternalBookingScreen> createState() =>
      _ProfessorExternalBookingScreenState();
}

class _ProfessorExternalBookingScreenState extends ConsumerState<ProfessorExternalBookingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _guestCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  String _channel = 'Walk-In';
  String? _selectedSlotId;
  int _durationMinutes = 5;

  @override
  void dispose() {
    _guestCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profId = ref.watch(selectedProfessorIdProvider);
    final instAsync = ref.watch(instructorByIdProvider(profId));
    final slotsAsync = ref.watch(instructorSlotsProvider(profId));
    final busy = ref.watch(professorActionsProvider);

    return Scaffold(
      appBar: KiwiAppBar(title: 'Add Outside-App Appointment'),
      body: AsyncStateView(
        value: instAsync,
        onRetry: () => ref.invalidate(instructorByIdProvider(profId)),
        builder: (inst) {
          return AsyncStateView(
            value: slotsAsync,
            onRetry: () => ref.invalidate(instructorSlotsProvider(profId)),
            builder: (allSlots) {
              final freeSlots = allSlots.where((s) => !s.isBooked).toList();
              final startId = (_selectedSlotId != null && freeSlots.any((s) => s.id == _selectedSlotId))
                  ? _selectedSlotId!
                  : (freeSlots.isNotEmpty ? freeSlots.first.id : null);
              final anchor = startId == null ? null : freeSlots.firstWhere((s) => s.id == startId);
              final neededBlocks = (_durationMinutes ~/ 5).clamp(1, 4);
              final chosen = anchor == null
                  ? const <OfficeSlot>[]
                  : (findContiguousWindow(allSlots, anchor, neededBlocks) ?? [anchor]);

              return SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Instructor: ${inst.name} (${inst.room})',
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _guestCtrl,
                        decoration: const InputDecoration(labelText: 'Student / Guest Name'),
                        validator: (v) => AppValidators.requiredField(v, fieldName: 'Student or guest name'),
                      ),
                      const SizedBox(height: 12),
                      Text('Source Channel', style: Theme.of(context).textTheme.titleSmall),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: ['Walk-In', 'Email', 'Telegram', 'Phone'].map((ch) {
                          return ChoiceChip(
                            label: Text(ch),
                            selected: _channel == ch,
                            onSelected: (_) => setState(() => _channel = ch),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 12),
                      if (freeSlots.isEmpty)
                        const Card(
                          child: Padding(
                            padding: EdgeInsets.all(14),
                            child: Text('No open 5-minute slots left. Publish or reopen hours first.'),
                          ),
                        )
                      else ...[
                        DropdownButtonFormField<String>(
                          initialValue: startId,
                          isExpanded: true,
                          decoration: const InputDecoration(labelText: 'Start Slot'),
                          items: freeSlots
                              .take(24)
                              .map((s) => DropdownMenuItem(
                                    value: s.id,
                                    child: Text(
                                      '${DateTimeUtils.friendlyDate(s.date)} · ${s.startTime}',
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ))
                              .toList(),
                          onChanged: (v) => setState(() => _selectedSlotId = v),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: AppConstants.slotDurationsMinutes.map((mins) {
                            final canExtend = anchor != null &&
                                findContiguousWindow(allSlots, anchor, mins ~/ 5) != null;
                            return ChoiceChip(
                              label: Text('$mins min'),
                              selected: chosen.length * 5 == mins,
                              onSelected: canExtend
                                  ? (_) => setState(() => _durationMinutes = mins)
                                  : null,
                            );
                          }).toList(),
                        ),
                      ],
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _notesCtrl,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: 'Topic / Notes',
                          hintText: 'e.g., Grade appeal or capstone check-in scheduled via email',
                        ),
                        validator: AppValidators.bookingReason,
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: busy || chosen.isEmpty
                              ? null
                              : () async {
                                  if (!(_formKey.currentState?.validate() ?? false)) return;
                                  try {
                                    await ref.read(professorActionsProvider.notifier).addExternalAppointment(
                                          instructor: inst,
                                          chosenSlots: [...chosen],
                                          guestName: _guestCtrl.text.trim(),
                                          channel: _channel,
                                          notes: _notesCtrl.text.trim(),
                                        );
                                    if (!context.mounted) return;
                                    context.pop();
                                  } catch (e) {
                                    if (!context.mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text('Could not reserve slot: $e')),
                                    );
                                  }
                                },
                          child: const Text('Reserve Outside-App Appointment'),
                        ),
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
