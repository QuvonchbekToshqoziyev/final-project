import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/meeting_note.dart';
import '../models/session_review.dart';
import 'app_dependencies_provider.dart';

class ReviewsNotifier extends AsyncNotifier<List<SessionReview>> {
  @override
  Future<List<SessionReview>> build() async {
    return ref.watch(repositoryProvider).fetchReviews();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => ref.read(repositoryProvider).fetchReviews());
  }

  Future<void> addReview(SessionReview review) async {
    await ref.read(repositoryProvider).addReview(review);
    await refresh();
  }
}

final reviewsProvider = AsyncNotifierProvider<ReviewsNotifier, List<SessionReview>>(
  ReviewsNotifier.new,
);

final meetingNoteProvider = FutureProvider.family<MeetingNote?, String>((ref, bookingId) async {
  return ref.watch(repositoryProvider).getMeetingNote(bookingId);
});
