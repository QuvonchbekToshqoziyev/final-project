import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_constants.dart';
import '../../state/app_dependencies_provider.dart';
import '../../state/app_settings_provider.dart';
import '../../state/bookings_provider.dart';
import '../../state/instructors_provider.dart';
import '../../state/requests_provider.dart';
import '../../widgets/kiwi_app_bar.dart';

/// Screen 38: Persisted preferences for Gemini API key, Dart REST server mode,
/// Dark Mode, Simulated Network Error (to demo Retry UI), and SQLite reset.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late final TextEditingController _geminiKeyCtrl;
  late final TextEditingController _serverUrlCtrl;

  @override
  void initState() {
    super.initState();
    final settings = ref.read(appSettingsProvider);
    _geminiKeyCtrl = TextEditingController(text: settings.geminiApiKey);
    _serverUrlCtrl = TextEditingController(text: settings.externalServerUrl);
  }

  @override
  void dispose() {
    _geminiKeyCtrl.dispose();
    _serverUrlCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(appSettingsProvider);
    final embedded = ref.watch(embeddedServerProvider);

    return Scaffold(
      appBar: KiwiAppBar(title: 'Settings & Diagnostics'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SwitchListTile(
            title: const Text('Dark Theme'),
            subtitle: const Text('Persisted via SharedPreferences'),
            value: settings.darkMode,
            onChanged: (v) => ref.read(appSettingsProvider.notifier).setDarkMode(v),
          ),
          const Divider(),
          SwitchListTile(
            title: const Text('Use Embedded Dart REST Server'),
            subtitle: Text(
              settings.useEmbeddedServer
                  ? 'Active on ${embedded.baseUrl}'
                  : 'Using external server: ${settings.externalServerUrl}',
            ),
            value: settings.useEmbeddedServer,
            onChanged: (v) {
              ref.read(appSettingsProvider.notifier).setUseEmbeddedServer(v);
              ref.invalidate(instructorsProvider);
              ref.invalidate(bookingsProvider);
            },
          ),
          if (!settings.useEmbeddedServer) ...[
            const SizedBox(height: 8),
            TextField(
              controller: _serverUrlCtrl,
              decoration: const InputDecoration(
                labelText: 'External Dart Backend URL',
                hintText: 'http://10.0.2.2:8080',
              ),
              onSubmitted: (v) => ref.read(appSettingsProvider.notifier).setExternalServerUrl(v.trim()),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () {
                  ref.read(appSettingsProvider.notifier).setExternalServerUrl(_serverUrlCtrl.text.trim());
                  ref.invalidate(instructorsProvider);
                },
                child: const Text('Apply Server URL'),
              ),
            ),
          ],
          const Divider(),
          SwitchListTile(
            title: const Text('Simulate REST Network Error'),
            subtitle: const Text('Enable to test loading/error/Retry UI states during demo'),
            value: settings.simulateNetworkError,
            onChanged: (v) => ref.read(appSettingsProvider.notifier).setSimulateNetworkError(v),
          ),
          const Divider(),
          const SizedBox(height: 8),
          TextField(
            controller: _geminiKeyCtrl,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Gemini API Key (optional)',
              hintText: 'Leave empty to use built-in offline AI advisor',
            ),
          ),
          const SizedBox(height: 8),
          FilledButton.tonal(
            onPressed: () async {
              await ref.read(appSettingsProvider.notifier).setGeminiApiKey(_geminiKeyCtrl.text);
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Gemini API key saved')),
              );
            },
            child: const Text('Save Gemini Key'),
          ),
          const SizedBox(height: 20),
          Text(
            'Developer Tools',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.analytics_outlined),
              title: const Text('System & Usage Analytics'),
              subtitle: const Text('Internal team metrics (bookings & slot usage)'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.pushNamed(AppRoutes.analytics),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
            onPressed: () async {
              await ref.read(localDatabaseProvider).resetAndReseed();
              ref.invalidate(instructorsProvider);
              ref.invalidate(bookingsProvider);
              ref.invalidate(requestsProvider);
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('SQLite database reset and re-seeded')),
              );
            },
            icon: const Icon(Icons.restore),
            label: const Text('Reset Local SQLite Database'),
          ),
        ],
      ),
    );
  }
}
