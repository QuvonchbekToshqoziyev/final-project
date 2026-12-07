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

    return Scaffold(
      appBar: KiwiAppBar(
        title: 'Notifications',
        actions: [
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
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: list.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, idx) {
              final n = list[idx];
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
          );
        },
      ),
    );
  }
}
