import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_constants.dart';
import '../../core/validators.dart';
import '../../models/session_review.dart';
import '../../state/bookings_provider.dart';
import '../../state/reviews_provider.dart';
import '../../widgets/kiwi_app_bar.dart';

/// Screen 31: Post-meeting feedback & rating screen for completed office hours.
class SessionReviewScreen extends ConsumerStatefulWidget {
  const SessionReviewScreen({super.key, required this.bookingId});

  final String bookingId;

  @override
  ConsumerState<SessionReviewScreen> createState() => _SessionReviewScreenState();
}

class _SessionReviewScreenState extends ConsumerState<SessionReviewScreen> {
  final _formKey = GlobalKey<FormState>();
  final _commentCtrl = TextEditingController();
  int _rating = 5;
  String _tag = '5 min was enough';

  static const _tags = [
    '5 min was enough',
    'Clear explanation',
    'Very helpful',
    'Solved my bug fast',
  ];

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bookings = ref.watch(bookingsProvider).value ?? const [];
    final booking = bookings.where((b) => b.id == widget.bookingId).firstOrNull;

    return Scaffold(
      appBar: KiwiAppBar(title: 'Rate Office-Hour Session'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                booking != null ? 'How was your session with ${booking.instructorName}?' : 'Rate Session',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              Row(
                children: List.generate(5, (idx) {
                  final star = idx + 1;
                  return IconButton(
                    icon: Icon(
                      star <= _rating ? Icons.star_rounded : Icons.star_border_rounded,
                      color: Colors.amber,
                      size: 34,
                    ),
                    onPressed: () => setState(() => _rating = star),
                  );
                }),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _tags.map((t) {
                  return ChoiceChip(
                    label: Text(t),
                    selected: _tag == t,
                    onSelected: (_) => setState(() => _tag = t),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _commentCtrl,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Session Feedback'),
                validator: (v) => AppValidators.requiredField(v, fieldName: 'Feedback'),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () async {
                    if (!(_formKey.currentState?.validate() ?? false)) return;
                    final review = SessionReview(
                      id: 'rev_${DateTime.now().millisecondsSinceEpoch}',
                      instructorId: booking?.instructorId ?? 'inst_karimov',
                      bookingId: widget.bookingId,
                      rating: _rating,
                      comment: _commentCtrl.text.trim(),
                      helpfulTag: _tag,
                      createdAt: DateTime.now().toIso8601String(),
                    );
                    await ref.read(reviewsProvider.notifier).addReview(review);
                    if (!context.mounted) return;
                    context.goNamed(AppRoutes.bookings);
                  },
                  child: const Text('Submit Review'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
