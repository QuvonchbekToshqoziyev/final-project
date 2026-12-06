import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/instructor_request.dart';
import 'app_dependencies_provider.dart';
import 'notifications_provider.dart';

class RequestsNotifier extends AsyncNotifier<List<InstructorRequest>> {
  @override
  Future<List<InstructorRequest>> build() async {
    return ref.watch(repositoryProvider).fetchRequests();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => ref.read(repositoryProvider).fetchRequests());
  }

  Future<InstructorRequest> createRequest(InstructorRequest req) async {
    final saved = await ref.read(repositoryProvider).createRequest(req);
    ref.invalidate(notificationsProvider);
    await refresh();
    return saved;
  }

  Future<InstructorRequest> updateStatus(String id, RequestStatus status, {String? reply}) async {
    final updated = await ref.read(repositoryProvider).updateRequestStatus(
          id,
          status,
          reply: reply,
        );
    await refresh();
    return updated;
  }
}

final requestsProvider = AsyncNotifierProvider<RequestsNotifier, List<InstructorRequest>>(
  RequestsNotifier.new,
);
