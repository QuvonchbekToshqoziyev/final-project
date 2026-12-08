import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_constants.dart';
import '../../core/date_time_utils.dart';
import '../../core/validators.dart';
import '../../models/instructor_request.dart';
import '../../state/instructors_provider.dart';
import '../../state/requests_provider.dart';
import '../../widgets/async_state_view.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/kiwi_app_bar.dart';

/// Screen 25: Ask an instructor for a custom office-hour time & track replies.
class InstructorRequestsScreen extends ConsumerStatefulWidget {
  const InstructorRequestsScreen({super.key});

  @override
  ConsumerState<InstructorRequestsScreen> createState() => _InstructorRequestsScreenState();
}

class _InstructorRequestsScreenState extends ConsumerState<InstructorRequestsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _timeCtrl = TextEditingController(text: '16:15');
  final _reasonCtrl = TextEditingController();
  String? _selectedInstructorId;
  int _durationMinutes = 5;
  bool _submitting = false;

  @override
  void dispose() {
    _timeCtrl.dispose();
    _reasonCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 16, minute: 15),
    );
    if (picked == null) return;
    final hh = picked.hour.toString().padLeft(2, '0');
    final mm = picked.minute.toString().padLeft(2, '0');
    _timeCtrl.text = '$hh:$mm';
  }

  @override
  Widget build(BuildContext context) {
    final instructors = ref.watch(allInstructorsProvider).value ?? const [];
    final requestsAsync = ref.watch(requestsProvider);
    final selectedId = _selectedInstructorId ?? (instructors.isNotEmpty ? instructors.first.id : null);

    return Scaffold(
      appBar: KiwiAppBar(title: 'Instructor Requests', isRootTab: true),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ask for a custom time',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 12),
                    if (instructors.isNotEmpty)
                      DropdownButtonFormField<String>(
                        initialValue: selectedId,
                        isExpanded: true,
                        decoration: const InputDecoration(labelText: 'Instructor'),
                        items: instructors
                            .map((i) => DropdownMenuItem(
                                  value: i.id,
                                  child: Text(
                                    '${i.name} (${i.subject})',
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ))
                            .toList(),
                        onChanged: (v) => setState(() => _selectedInstructorId = v),
                      ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _timeCtrl,
                      decoration: InputDecoration(
                        labelText: 'Preferred Time (HH:MM)',
                        suffixIcon: IconButton(
                          tooltip: 'Pick time',
                          icon: const Icon(Icons.access_time),
                          onPressed: _pickTime,
                        ),
                      ),
                      validator: AppValidators.preferredTime,
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: AppConstants.slotDurationsMinutes.map((mins) {
                        return ChoiceChip(
                          label: Text('$mins min'),
                          selected: _durationMinutes == mins,
                          onSelected: (_) => setState(() => _durationMinutes = mins),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _reasonCtrl,
                      maxLines: 2,
                      decoration: const InputDecoration(labelText: 'Reason'),
                      validator: AppValidators.bookingReason,
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: _submitting || selectedId == null
                            ? null
                            : () async {
                                if (!(_formKey.currentState?.validate() ?? false)) return;
                                setState(() => _submitting = true);
                                final inst = instructors.firstWhere((i) => i.id == selectedId);
                                final req = InstructorRequest(
                                  id: 'req_${DateTime.now().millisecondsSinceEpoch}',
                                  instructorId: inst.id,
                                  instructorName: inst.name,
                                  preferredDate: DateTimeUtils.formatIsoDate(
                                    DateTime.now().add(const Duration(days: 1)),
                                  ),
                                  preferredTime: _timeCtrl.text.trim(),
                                  durationMinutes: _durationMinutes,
                                  reason: _reasonCtrl.text.trim(),
                                  status: RequestStatus.pending,
                                  instructorReply: '',
                                  createdAt: DateTime.now().toIso8601String(),
                                );
                                await ref.read(requestsProvider.notifier).createRequest(req);
                                _reasonCtrl.clear();
                                if (mounted) setState(() => _submitting = false);
                              },
                        child: const Text('Send Request'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'My Requests',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: ['All', 'Pending', 'Accepted'].map((filter) {
                final selectedFilter = ref.watch(requestFilterProvider);
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(filter),
                    selected: selectedFilter == filter,
                    onSelected: (_) => ref.read(requestFilterProvider.notifier).setFilter(filter),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 8),
          AsyncStateView(
            value: requestsAsync,
            onRetry: () => ref.read(requestsProvider.notifier).refresh(),
            emptyTitle: 'No custom time requests yet',
            builder: (list) {
              final selectedFilter = ref.watch(requestFilterProvider);
              final filtered = list.where((r) {
                return switch (selectedFilter) {
                  'Pending' => r.status == RequestStatus.pending,
                  'Accepted' => r.status == RequestStatus.accepted,
                  _ => true,
                };
              }).toList();
              if (filtered.isEmpty) {
                return Text('No $selectedFilter requests yet.');
              }
              return Column(
                children: filtered.map((r) {
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      title: Text(r.instructorName, style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text('${DateTimeUtils.friendlyDate(r.preferredDate)} · ${r.preferredTime} (${r.durationMinutes} min)'),
                      trailing: StatusBadge.fromStatus(r.status.value),
                      onTap: () => context.pushNamed(
                        AppRoutes.requestDetail,
                        pathParameters: {'requestId': r.id},
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}
