import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/reminder.dart';
import 'app_dependencies_provider.dart';

class RemindersNotifier extends AsyncNotifier<List<SlotReminder>> {
  @override
  Future<List<SlotReminder>> build() async {
    return ref.watch(repositoryProvider).getReminders();
  }

  Future<void> saveReminder(SlotReminder reminder) async {
    await ref.read(repositoryProvider).saveReminder(reminder);
    state = AsyncData(await ref.read(repositoryProvider).getReminders());
  }

  Future<void> toggleReminder(SlotReminder reminder) async {
    await saveReminder(reminder.copyWith(isEnabled: !reminder.isEnabled));
  }

  Future<void> deleteReminder(String id) async {
    await ref.read(repositoryProvider).deleteReminder(id);
    state = AsyncData(await ref.read(repositoryProvider).getReminders());
  }
}

final remindersProvider = AsyncNotifierProvider<RemindersNotifier, List<SlotReminder>>(
  RemindersNotifier.new,
);
