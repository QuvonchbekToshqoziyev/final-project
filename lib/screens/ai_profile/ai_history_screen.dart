import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_constants.dart';
import '../../state/ai_provider.dart';
import '../../widgets/async_state_view.dart';
import '../../widgets/kiwi_app_bar.dart';

/// Screen 35: Persisted history of past AI-generated meeting agendas & recommendations.
class AiHistoryScreen extends ConsumerWidget {
  const AiHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(aiHistoryProvider);

    return Scaffold(
      appBar: KiwiAppBar(title: 'AI Prep History'),
      body: AsyncStateView(
        value: historyAsync,
        onRetry: () => ref.invalidate(aiHistoryProvider),
        emptyTitle: 'No AI history yet',
        emptySubtitle: 'Generate a reason or ask the slot advisor to save entries here.',
        builder: (items) {
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            itemBuilder: (context, idx) {
              final item = items[idx];
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  title: Text('${item.recommendedInstructorName} · ${item.recommendedDurationMinutes} min',
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text('${item.generatedReason}\nPrompt: ${item.prompt}'),
                  isThreeLine: true,
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.pushNamed(
                    AppRoutes.instructorDetail,
                    pathParameters: {'instructorId': item.recommendedInstructorId},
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
