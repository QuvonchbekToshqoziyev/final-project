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

/// Screen 18: Express booking defaulting to 5 minutes with selectable 5/10/15/20-min duration.
class QuickFiveMinBookScreen extends ConsumerStatefulWidget {
  const QuickFiveMinBookScreen({super.key, required this.instructorId});

  final String instructorId;

  @override
  ConsumerState<QuickFiveMinBookScreen> createState() => _QuickFiveMinBookScreenState();
}

class _QuickFiveMinBookScreenState extends ConsumerState<QuickFiveMinBookScreen> {
  final _formKey = GlobalKey<FormState>();
  final _reasonCtrl = TextEditingController();
  int _selectedMinutes = 5;
  bool _busy = false;

  @override
  void dispose() {
    _reasonCtrl.dispose();
    super.dispose();
  }

  List<OfficeSlot> _findFirstContiguousRun(List<OfficeSlot> slots, int durationMinutes) {
    final neededBlocks = durationMinutes ~/ 5;
    final open = slots.where((s) => !s.isBooked).toList();
    if (open.length < neededBlocks) return const [];
    for (var i = 0; i <= open.length - neededBlocks; i++) {
      final candidate = open.sublist(i, i + neededBlocks);
      if (OfficeSlot.areConsecutive(candidate)) {
        return candidate;
      }
    }
    return const [];
  }

  @override
  Widget build(BuildContext context) {
    final instructorAsync = ref.watch(instructorByIdProvider(widget.instructorId));
    final slotsAsync = ref.watch(instructorSlotsProvider(widget.instructorId));

    return Scaffold(
      appBar: KiwiAppBar(title: 'Quick Slot Booking'),
      body: AsyncStateView(
        value: instructorAsync,
        onRetry: () => ref.invalidate(instructorByIdProvider(widget.instructorId)),
        builder: (inst) {
          return AsyncStateView(
            value: slotsAsync,
            onRetry: () => ref.invalidate(instructorSlotsProvider(widget.instructorId)),
            builder: (slots) {
              final chosen = _findFirstContiguousRun(slots, _selectedMinutes);

              return SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Meeting Duration (default 5 min)',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: AppConstants.slotDurationsMinutes.map((mins) {
                          return ChoiceChip(
                            label: Text(mins == 5 ? '5 min (Default)' : '$mins min'),
                            selected: _selectedMinutes == mins,
                            onSelected: (_) => setState(() => _selectedMinutes = mins),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 14),
                      if (chosen.isEmpty)
                        Card(
                          color: AppTheme.amberWarning.withValues(alpha: 0.1),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'No contiguous $_selectedMinutes-minute window is open right now.',
                                  style: const TextStyle(fontWeight: FontWeight.w600),
                                ),
                                const SizedBox(height: 8),
                                OutlinedButton(
                                  onPressed: () => context.pushNamed(
                                    AppRoutes.fiveMinSlotGrid,
                                    pathParameters: {'instructorId': inst.id},
                                  ),
                                  child: const Text('Pick Manually in 5-Min Grid'),
                                ),
                              ],
                            ),
                          ),
                        )
                      else ...[
                        Card(
                          color: AppTheme.skyAccent.withValues(alpha: 0.08),
                          child: ListTile(
                            leading: const CircleAvatar(
                              backgroundColor: AppTheme.navyPrimary,
                              child: Icon(Icons.bolt, color: Colors.white),
                            ),
                            title: Text(
                              'Next $_selectedMinutes-Min Slot · ${inst.name}',
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                            subtitle: Text(
                              '${DateTimeUtils.friendlyDate(chosen.first.date)} · ${chosen.first.startTime}–${chosen.last.endTime} · ${inst.room}',
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _reasonCtrl,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            labelText: 'Meeting Reason (at least 10 chars)',
                            hintText: 'e.g., Clarify one slide from Week 7 lecture on Riverpod.',
                          ),
                          validator: AppValidators.bookingReason,
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: _busy
                                ? null
                                : () async {
                                    if (!(_formKey.currentState?.validate() ?? false)) return;
                                    setState(() => _busy = true);
                                    final summary = OfficeSlot.summarizeSelection(chosen);
                                    final booking = Booking(
                                      id: 'bk_${DateTime.now().millisecondsSinceEpoch}',
                                      instructorId: inst.id,
                                      instructorName: inst.name,
                                      room: inst.room,
                                      slotIds: chosen.map((s) => s.id).toList(),
                                      date: chosen.first.date,
                                      startTime: summary.startTime,
                                      endTime: summary.endTime,
                                      durationMinutes: summary.durationMinutes,
                                      topicCategory: _selectedMinutes == 5
                                          ? 'Quick Question (5 min)'
                                          : 'Project Scope',
                                      reason: _reasonCtrl.text.trim(),
                                      prepNotes: '',
                                      status: BookingStatus.confirmed,
                                      createdAt: DateTime.now().toIso8601String(),
                                    );
                                    final saved = await ref.read(bookingsProvider.notifier).createBooking(booking);
                                    if (!context.mounted) return;
                                    context.pushReplacementNamed(
                                      AppRoutes.bookingConfirmed,
                                      pathParameters: {'bookingId': saved.id},
                                    );
                                  },
                            icon: const Icon(Icons.bolt),
                            label: Text('Book $_selectedMinutes-Min Slot Now'),
                          ),
                        ),
                      ],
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
