import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_constants.dart';
import '../../core/date_time_utils.dart';
import '../../state/reminders_provider.dart';
import '../../widgets/async_state_view.dart';
import '../../widgets/kiwi_app_bar.dart';

/// Screen 27: Reminders list solving survey feedback ("would be better if there is a reminder").
class RemindersScreen extends ConsumerWidget {
  const RemindersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final remindersAsync = ref.watch(remindersProvider);

    return Scaffold(
      appBar: KiwiAppBar(title: 'Office-Hour Reminders'),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.pushNamed(AppRoutes.reminderForm),
        icon: const Icon(Icons.alarm_add),
        label: const Text('New Reminder'),
      ),
      body: AsyncStateView(
        value: remindersAsync,
        onRetry: () => ref.invalidate(remindersProvider),
        emptyTitle: 'No reminders yet',
        emptySubtitle: 'Tap New Reminder to stay notified before your 5-minute slot.',
        builder: (list) {
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: list.length,
            itemBuilder: (context, idx) {
              final rem = list[idx];
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: SwitchListTile(
                  value: rem.isEnabled,
                  onChanged: (_) => ref.read(remindersProvider.notifier).toggleReminder(rem),
                  title: Text(rem.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(
                    '${DateTimeUtils.friendlyDate(rem.date)} at ${rem.time} · ${rem.minutesBefore} min before\n${rem.note}',
                  ),
                  isThreeLine: true,
                  secondary: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => ref.read(remindersProvider.notifier).deleteReminder(rem.id),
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
