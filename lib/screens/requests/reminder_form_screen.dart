import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/date_time_utils.dart';
import '../../core/validators.dart';
import '../../models/reminder.dart';
import '../../state/instructors_provider.dart';
import '../../state/reminders_provider.dart';
import '../../widgets/kiwi_app_bar.dart';

/// Screen 28: Validated form for creating a persistent local slot reminder.
class ReminderFormScreen extends ConsumerStatefulWidget {
  const ReminderFormScreen({super.key});

  @override
  ConsumerState<ReminderFormScreen> createState() => _ReminderFormScreenState();
}

class _ReminderFormScreenState extends ConsumerState<ReminderFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _timeCtrl = TextEditingController(text: '14:00');
  final _noteCtrl = TextEditingController();
  String _selectedInstructor = 'Dr. A. Karimov';
  int _minutesBefore = 10;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _timeCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 14, minute: 0),
    );
    if (picked == null) return;
    final hh = picked.hour.toString().padLeft(2, '0');
    final mm = picked.minute.toString().padLeft(2, '0');
    _timeCtrl.text = '$hh:$mm';
  }

  @override
  Widget build(BuildContext context) {
    final instructors = ref.watch(allInstructorsProvider).value ?? const [];
    final names = instructors.isNotEmpty
        ? instructors.map((i) => i.name).toList()
        : ['Dr. A. Karimov', 'Prof. N. Rashidova'];
    if (!names.contains(_selectedInstructor)) {
      _selectedInstructor = names.first;
    }

    return Scaffold(
      appBar: KiwiAppBar(title: 'Create Slot Reminder'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _titleCtrl,
                decoration: const InputDecoration(labelText: 'Reminder Title (e.g., Review SQL schema)'),
                validator: (v) => AppValidators.requiredField(v, fieldName: 'Reminder title'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _selectedInstructor,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Instructor'),
                items: names.map((n) => DropdownMenuItem(value: n, child: Text(n))).toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _selectedInstructor = v);
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _timeCtrl,
                decoration: InputDecoration(
                  labelText: 'Slot Time (HH:MM)',
                  suffixIcon: IconButton(
                    tooltip: 'Pick time',
                    icon: const Icon(Icons.schedule),
                    onPressed: _pickTime,
                  ),
                ),
                validator: AppValidators.preferredTime,
              ),
              const SizedBox(height: 12),
              Text('Remind me before slot', style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [5, 10, 15, 30].map((m) {
                  return ChoiceChip(
                    label: Text('$m min'),
                    selected: _minutesBefore == m,
                    onSelected: (_) => setState(() => _minutesBefore = m),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _noteCtrl,
                decoration: const InputDecoration(labelText: 'Note (e.g., Room 305, bring laptop)'),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () async {
                    if (!(_formKey.currentState?.validate() ?? false)) return;
                    final reminder = SlotReminder(
                      id: 'rem_${DateTime.now().millisecondsSinceEpoch}',
                      bookingId: null,
                      title: _titleCtrl.text.trim(),
                      instructorName: _selectedInstructor,
                      date: DateTimeUtils.formatIsoDate(DateTime.now()),
                      time: _timeCtrl.text.trim(),
                      minutesBefore: _minutesBefore,
                      isEnabled: true,
                      note: _noteCtrl.text.trim(),
                    );
                    await ref.read(remindersProvider.notifier).saveReminder(reminder);
                    if (!context.mounted) return;
                    context.pop();
                  },
                  child: const Text('Save Reminder'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
