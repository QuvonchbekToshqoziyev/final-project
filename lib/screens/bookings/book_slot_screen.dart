import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_constants.dart';
import '../../core/app_theme.dart';
import '../../core/date_time_utils.dart';
import '../../core/validators.dart';
import '../../models/booking.dart';
import '../../models/office_slot.dart';
import '../../state/bookings_provider.dart';
import '../../state/instructors_provider.dart';
import '../../state/slots_provider.dart';
import '../../widgets/async_state_view.dart';
import '../../widgets/kiwi_app_bar.dart';

/// Screen 17: Validated booking form with selectable meeting duration (defaults to 5 min).
class BookSlotScreen extends ConsumerStatefulWidget {
  const BookSlotScreen({
    super.key,
    required this.instructorId,
    required this.slotId,
  });

  final String instructorId;
  final String slotId;

  @override
  ConsumerState<BookSlotScreen> createState() => _BookSlotScreenState();
}

class _BookSlotScreenState extends ConsumerState<BookSlotScreen> {
  final _formKey = GlobalKey<FormState>();
  final _reasonCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  String _topicCategory = AppConstants.topicCategories.first;
  int? _overrideDurationMinutes;
  bool _submitting = false;

  @override
  void dispose() {
    _reasonCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  List<OfficeSlot> _resolveChosenSlots(List<OfficeSlot> allSlots, List<String> selectedIds) {
    final idsToUse = selectedIds.isNotEmpty ? selectedIds : [widget.slotId];
    final initial = allSlots.where((s) => idsToUse.contains(s.id)).toList();
    if (initial.isEmpty) return const [];

    final targetMins = _overrideDurationMinutes ?? (initial.length * 5);
    final neededBlocks = (targetMins ~/ 5).clamp(1, 4);
    final startIdx = allSlots.indexWhere((s) => s.id == initial.first.id);
    if (startIdx == -1 || startIdx + neededBlocks > allSlots.length) {
      return initial;
    }

    final candidate = allSlots.sublist(startIdx, startIdx + neededBlocks);
    if (candidate.any((s) => s.isBooked) || !OfficeSlot.areConsecutive(candidate)) {
      return initial;
    }
    return candidate;
  }

  bool _canExtendTo(List<OfficeSlot> allSlots, OfficeSlot firstSlot, int durationMinutes) {
    final neededBlocks = durationMinutes ~/ 5;
    final startIdx = allSlots.indexWhere((s) => s.id == firstSlot.id);
    if (startIdx == -1 || startIdx + neededBlocks > allSlots.length) return false;
    final candidate = allSlots.sublist(startIdx, startIdx + neededBlocks);
    return !candidate.any((s) => s.isBooked) && OfficeSlot.areConsecutive(candidate);
  }

  Future<void> _useAiDraft() async {
    final draft = await context.pushNamed<String>(AppRoutes.aiReasonGenerator);
    if (draft != null && draft.trim().isNotEmpty && mounted) {
      setState(() => _reasonCtrl.text = draft.trim());
    }
  }

  Future<void> _confirmBooking(String instName, String room, List<OfficeSlot> chosenSlots) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (chosenSlots.isEmpty) return;

    setState(() => _submitting = true);
    try {
      final summary = OfficeSlot.summarizeSelection(chosenSlots);
      final booking = Booking(
        id: 'bk_${DateTime.now().millisecondsSinceEpoch}',
        instructorId: widget.instructorId,
        instructorName: instName,
        room: room,
        slotIds: chosenSlots.map((s) => s.id).toList(),
        date: chosenSlots.first.date,
        startTime: summary.startTime,
        endTime: summary.endTime,
        durationMinutes: summary.durationMinutes,
        topicCategory: _topicCategory,
        reason: _reasonCtrl.text.trim(),
        prepNotes: _notesCtrl.text.trim(),
        status: BookingStatus.confirmed,
        createdAt: DateTime.now().toIso8601String(),
      );
      final saved = await ref.read(bookingsProvider.notifier).createBooking(booking);
      ref.read(selectedSlotIdsProvider.notifier).clear();
      if (!mounted) return;
      context.pushReplacementNamed(
        AppRoutes.bookingConfirmed,
        pathParameters: {'bookingId': saved.id},
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Booking failed: $e')),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final instructorAsync = ref.watch(instructorByIdProvider(widget.instructorId));
    final slotsAsync = ref.watch(instructorSlotsProvider(widget.instructorId));
    final selectedIds = ref.watch(selectedSlotIdsProvider);

    return Scaffold(
      appBar: KiwiAppBar(title: 'Book Office-Hour Slot'),
      body: AsyncStateView(
        value: instructorAsync,
        onRetry: () => ref.invalidate(instructorByIdProvider(widget.instructorId)),
        builder: (inst) {
          return AsyncStateView(
            value: slotsAsync,
            onRetry: () => ref.invalidate(instructorSlotsProvider(widget.instructorId)),
            builder: (allSlots) {
              final chosen = _resolveChosenSlots(allSlots, selectedIds);
              if (chosen.isEmpty) {
                return const Center(child: Text('Selected slot could not be found.'));
              }
              final summary = OfficeSlot.summarizeSelection(chosen);

              return SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Card(
                        color: AppTheme.skyAccent.withValues(alpha: 0.08),
                        child: ListTile(
                          leading: const CircleAvatar(
                            backgroundColor: AppTheme.navyPrimary,
                            child: Icon(Icons.event_available, color: Colors.white),
                          ),
                          title: Text(inst.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                          subtitle: Text(
                            '${DateTimeUtils.friendlyDate(chosen.first.date)} · ${summary.startTime}–${summary.endTime} (${summary.durationMinutes} min)\n${inst.room} (${inst.building})',
                          ),
                          isThreeLine: true,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Meeting Duration',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: AppConstants.slotDurationsMinutes.map((mins) {
                          final available = _canExtendTo(allSlots, chosen.first, mins);
                          return ChoiceChip(
                            label: Text(mins == 5 ? '5 min (Default)' : '$mins min'),
                            selected: summary.durationMinutes == mins,
                            onSelected: available
                                ? (_) => setState(() => _overrideDurationMinutes = mins)
                                : null,
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 14),
                      DropdownButtonFormField<String>(
                        initialValue: _topicCategory,
                        decoration: const InputDecoration(labelText: 'Topic Category'),
                        items: AppConstants.topicCategories
                            .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _topicCategory = v);
                        },
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Reason for meeting',
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                          ),
                          TextButton.icon(
                            onPressed: _useAiDraft,
                            icon: const Icon(Icons.auto_awesome, size: 16),
                            label: const Text('Draft with AI'),
                          ),
                        ],
                      ),
                      TextFormField(
                        controller: _reasonCtrl,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          hintText: 'e.g., Quick check on Riverpod state management for final project...',
                          helperText: 'Required, at least 10 characters',
                        ),
                        validator: AppValidators.bookingReason,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _notesCtrl,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: 'Personal Prep Notes (optional)',
                          hintText: 'Files, slides, or specific question numbers to bring',
                        ),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: _submitting
                              ? null
                              : () => _confirmBooking(inst.name, inst.room, chosen),
                          child: _submitting
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                )
                              : Text('Confirm ${summary.durationMinutes}-Min Booking'),
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: () => context.pop(),
                          child: const Text('Cancel'),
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
