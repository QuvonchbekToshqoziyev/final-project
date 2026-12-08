import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/app_notification.dart';
import 'app_dependencies_provider.dart';

class NotificationsNotifier extends AsyncNotifier<List<AppNotification>> {
  @override
  Future<List<AppNotification>> build() async {
    return ref.watch(repositoryProvider).getNotifications();
  }

  Future<void> markRead(String id) async {
    await ref.read(repositoryProvider).markNotificationRead(id);
    state = AsyncData(await ref.read(repositoryProvider).getNotifications());
  }

  Future<void> markAllRead() async {
    final current = state.value ?? const <AppNotification>[];
    for (final item in current.where((n) => !n.isRead)) {
      await ref.read(repositoryProvider).markNotificationRead(item.id);
    }
    state = AsyncData(await ref.read(repositoryProvider).getNotifications());
  }

  Future<void> clearAll() async {
    await ref.read(repositoryProvider).clearNotifications();
    state = const AsyncData([]);
  }
}

final notificationsProvider =
    AsyncNotifierProvider<NotificationsNotifier, List<AppNotification>>(
  NotificationsNotifier.new,
);

class NotificationsUnreadOnlyNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void toggle() => state = !state;
}

final notificationsUnreadOnlyProvider = NotifierProvider<NotificationsUnreadOnlyNotifier, bool>(
  NotificationsUnreadOnlyNotifier.new,
);
