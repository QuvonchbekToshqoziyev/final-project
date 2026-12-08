import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../state/notifications_provider.dart';
import '../../widgets/async_state_view.dart';
import '../../widgets/kiwi_app_bar.dart';

/// Screen 29: Activity notifications center persisted in SQLite.
class NotificationsCenterScreen extends ConsumerWidget {
  const NotificationsCenterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifsAsync = ref.watch(notificationsProvider);
    final unreadOnly = ref.watch(notificationsUnreadOnlyProvider);

    return Scaffold(
      appBar: KiwiAppBar(
        title: 'Notifications',
        actions: [
          TextButton(
            onPressed: () => ref.read(notificationsProvider.notifier).markAllRead(),
            child: const Text('Read all'),
          ),
          TextButton(
            onPressed: () => ref.read(notificationsProvider.notifier).clearAll(),
            child: const Text('Clear'),
          ),
        ],
      ),
      body: AsyncStateView(
        value: notifsAsync,
        onRetry: () => ref.invalidate(notificationsProvider),
        emptyTitle: 'All caught up!',
        emptySubtitle: 'Booking confirmations and request updates appear here.',
        builder: (list) {
          final visible = unreadOnly ? list.where((n) => !n.isRead).toList() : list;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Row(
                  children: [
                    FilterChip(
                      label: Text('Unread only (${list.where((n) => !n.isRead).length})'),
                      selected: unreadOnly,
                      onSelected: (_) =>
                          ref.read(notificationsUnreadOnlyProvider.notifier).toggle(),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: visible.isEmpty
                    ? const Center(child: Text('No unread notifications.'))
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: visible.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, idx) {
                          final n = visible[idx];
                          return Card(
                            child: ListTile(
                              leading: Icon(
                                n.isRead ? Icons.notifications_none : Icons.notifications_active,
                                color: n.isRead ? Colors.grey : Theme.of(context).colorScheme.secondary,
                              ),
                              title: Text(
                                n.title,
                                style: TextStyle(fontWeight: n.isRead ? FontWeight.w500 : FontWeight.w700),
                              ),
                              subtitle: Text(n.body),
                              onTap: () async {
                                await ref.read(notificationsProvider.notifier).markRead(n.id);
                                if (n.relatedRoute != null && context.mounted) {
                                  context.push(n.relatedRoute!);
                                }
                              },
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
