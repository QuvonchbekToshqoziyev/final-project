import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../state/ai_provider.dart';
import '../../widgets/async_state_view.dart';
import '../../widgets/kiwi_app_bar.dart';

/// Screen 33: Generates a concise booking reason & 3-point 5-min agenda via Gemini REST API.
class AiReasonGeneratorScreen extends ConsumerStatefulWidget {
  const AiReasonGeneratorScreen({super.key});

  @override
  ConsumerState<AiReasonGeneratorScreen> createState() => _AiReasonGeneratorScreenState();
}

class _AiReasonGeneratorScreenState extends ConsumerState<AiReasonGeneratorScreen> {
  final _promptCtrl = TextEditingController();
  int _preferredMins = 5;

  @override
  void dispose() {
    _promptCtrl.dispose();
    super.dispose();
  }

  Future<void> _generate() async {
    await ref.read(aiAdviceProvider.notifier).generate(
          prompt: _promptCtrl.text,
          preferredMinutes: _preferredMins,
        );
  }

  @override
  Widget build(BuildContext context) {
    final adviceAsync = ref.watch(aiAdviceProvider);

    return Scaffold(
      appBar: KiwiAppBar(title: 'AI Reason Writer'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _promptCtrl,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Describe your question or bug',
              hintText: 'e.g., My SQLite foreign key throws constraint error when deleting a booking.',
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            children: [5, 10, 15].map((m) {
              return ChoiceChip(
                label: Text('$m-min goal'),
                selected: _preferredMins == m,
                onSelected: (_) => setState(() => _preferredMins = m),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: adviceAsync.isLoading ? null : _generate,
              icon: const Icon(Icons.auto_awesome),
              label: const Text('Generate Reason & Agenda'),
            ),
          ),
          const SizedBox(height: 18),
          AsyncStateView(
            value: adviceAsync,
            onRetry: _generate,
            isEmpty: (s) => s == null,
            emptyTitle: 'Ready to draft',
            emptySubtitle: 'Enter your question above and tap Generate.',
            emptyIcon: Icons.auto_awesome_outlined,
            builder: (advice) {
              final item = advice!;
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Suggested Reason (${item.source})',
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 6),
                      Text(item.generatedReason),
                      const Divider(height: 22),
                      const Text('5-Min Talking Points', style: TextStyle(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 6),
                      ...item.talkingPoints.map(
                        (pt) => Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Text(pt),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.tonal(
                          onPressed: () => context.pop(item.generatedReason),
                          child: const Text('Use This Reason in Booking'),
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
