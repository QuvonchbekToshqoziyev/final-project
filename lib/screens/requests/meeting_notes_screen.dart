import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/meeting_note.dart';
import '../../state/app_dependencies_provider.dart';
import '../../state/reviews_provider.dart';
import '../../widgets/async_state_view.dart';
import '../../widgets/kiwi_app_bar.dart';

/// Screen 30: Meeting notes & action items tied to a specific booking.
class MeetingNotesScreen extends ConsumerStatefulWidget {
  const MeetingNotesScreen({super.key, required this.bookingId});

  final String bookingId;

  @override
  ConsumerState<MeetingNotesScreen> createState() => _MeetingNotesScreenState();
}

class _MeetingNotesScreenState extends ConsumerState<MeetingNotesScreen> {
  final _contentCtrl = TextEditingController();
  final _actionsCtrl = TextEditingController();
  bool _hydrated = false;

  @override
  void dispose() {
    _contentCtrl.dispose();
    _actionsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final noteAsync = ref.watch(meetingNoteProvider(widget.bookingId));

    return Scaffold(
      appBar: KiwiAppBar(title: 'Meeting Notes'),
      body: AsyncStateView(
        value: noteAsync,
        isEmpty: (_) => false,
        onRetry: () => ref.invalidate(meetingNoteProvider(widget.bookingId)),
        builder: (existing) {
          if (!_hydrated) {
            _contentCtrl.text = existing?.content ?? '';
            _actionsCtrl.text = existing?.actionItems ?? '';
            _hydrated = true;
          }
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  controller: _contentCtrl,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    labelText: 'Key Takeaways',
                    hintText: 'Write what the professor explained during your 5-min slot...',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _actionsCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Action Items / Next Steps',
                    hintText: 'e.g., Fix foreign key migration before Friday...',
                  ),
                ),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () async {
                      final note = MeetingNote(
                        id: existing?.id ?? 'note_${DateTime.now().millisecondsSinceEpoch}',
                        bookingId: widget.bookingId,
                        content: _contentCtrl.text.trim(),
                        actionItems: _actionsCtrl.text.trim(),
                        updatedAt: DateTime.now().toIso8601String(),
                      );
                      await ref.read(repositoryProvider).saveMeetingNote(note);
                      ref.invalidate(meetingNoteProvider(widget.bookingId));
                      if (!context.mounted) return;
                      context.pop();
                    },
                    icon: const Icon(Icons.save_outlined),
                    label: const Text('Save Notes'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
