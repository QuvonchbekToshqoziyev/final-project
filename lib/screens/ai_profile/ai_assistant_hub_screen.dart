import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_constants.dart';
import '../../core/app_theme.dart';
import '../../state/ai_provider.dart';
import '../../state/app_settings_provider.dart';
import '../../widgets/kiwi_app_bar.dart';

/// Screen 32: AI Office-Hours Prep Hub linking Gemini Reason Writer, Slot Advisor, and History.
class AiAssistantHubScreen extends ConsumerWidget {
  const AiAssistantHubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingsProvider);
    final historyCount = ref.watch(aiHistoryProvider).value?.length ?? 0;
    final hasKey = settings.geminiApiKey.isNotEmpty;

    return Scaffold(
      appBar: KiwiAppBar(title: 'AI Office-Hours Assistant'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.navyPrimary, Color(0xFF344FA1)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.auto_awesome, color: Colors.amberAccent),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Gemini Prep Assistant',
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        hasKey
                            ? 'Connected to Gemini REST API. Ready to craft 5-minute meeting agendas.'
                            : 'Running in Smart Offline Fallback mode. Add a Gemini API key in Settings anytime.',
                        style: const TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.asset(
                    'assets/images/onboarding_ai.jpg',
                    width: 76,
                    height: 76,
                    fit: BoxFit.cover,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const CircleAvatar(child: Icon(Icons.edit_note)),
              title: const Text('5-Minute Reason & Agenda Writer',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              subtitle: const Text('Turn a messy question into a crisp reason + 3 talking points.'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.pushNamed(AppRoutes.aiReasonGenerator),
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: ListTile(
              leading: const CircleAvatar(child: Icon(Icons.psychology_alt)),
              title: const Text('Smart Instructor & Slot Advisor',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              subtitle: const Text('Recommends which professor to visit and whether 5 or 10 min is best.'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.pushNamed(AppRoutes.aiSlotAdvisor),
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: ListTile(
              leading: const CircleAvatar(child: Icon(Icons.history)),
              title: Text('Saved AI Prep History ($historyCount)',
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: const Text('Review past generated reasons & agendas stored in SQLite.'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.pushNamed(AppRoutes.aiHistory),
            ),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => context.pushNamed(AppRoutes.settings),
            icon: const Icon(Icons.key),
            label: Text(hasKey ? 'Update Gemini API Key' : 'Configure Gemini API Key'),
          ),
        ],
      ),
    );
  }
}
