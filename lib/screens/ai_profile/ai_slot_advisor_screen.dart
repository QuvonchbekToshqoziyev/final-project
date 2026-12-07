import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_constants.dart';
import '../../state/ai_provider.dart';
import '../../widgets/async_state_view.dart';
import '../../widgets/kiwi_app_bar.dart';

/// Screen 34: Recommends the best instructor and 5/10/15-min duration for a student's question.
class AiSlotAdvisorScreen extends ConsumerStatefulWidget {
  const AiSlotAdvisorScreen({super.key});

  @override
  ConsumerState<AiSlotAdvisorScreen> createState() => _AiSlotAdvisorScreenState();
}

class _AiSlotAdvisorScreenState extends ConsumerState<AiSlotAdvisorScreen> {
  final _topicCtrl = TextEditingController();

  @override
  void dispose() {
    _topicCtrl.dispose();
    super.dispose();
  }

  Future<void> _analyze() async {
    await ref.read(aiAdviceProvider.notifier).generate(prompt: _topicCtrl.text);
  }

  @override
  Widget build(BuildContext context) {
    final adviceAsync = ref.watch(aiAdviceProvider);

    return Scaffold(
      appBar: KiwiAppBar(title: 'AI Instructor & Slot Advisor'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _topicCtrl,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'What do you need help with?',
              hintText: 'e.g., Graph Dijkstra proof, Flutter Riverpod architecture, or SQL indexing...',
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: adviceAsync.isLoading ? null : _analyze,
              icon: const Icon(Icons.psychology),
              label: const Text('Recommend Instructor & Slot'),
            ),
          ),
          const SizedBox(height: 18),
          AsyncStateView(
            value: adviceAsync,
            onRetry: _analyze,
            isEmpty: (s) => s == null,
            emptyTitle: 'Describe your topic',
            emptySubtitle: 'AI will match your topic to the right professor and slot duration.',
            emptyIcon: Icons.psychology_outlined,
            builder: (advice) {
              final item = advice!;
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Recommended: ${item.recommendedInstructorName}',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 4),
                      Text('Ideal duration: ${item.recommendedDurationMinutes} minutes'),
                      const SizedBox(height: 8),
                      Text(item.generatedReason),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: () => context.pushNamed(
                            AppRoutes.fiveMinSlotGrid,
                            pathParameters: {'instructorId': item.recommendedInstructorId},
                          ),
                          child: const Text('View Instructor’s 5-Min Slots'),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
