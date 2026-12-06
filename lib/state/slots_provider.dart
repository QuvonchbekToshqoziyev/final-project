import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/office_slot.dart';
import 'app_dependencies_provider.dart';

final instructorSlotsProvider =
    FutureProvider.family<List<OfficeSlot>, String>((ref, instructorId) async {
  return ref.watch(repositoryProvider).fetchInstructorSlots(instructorId);
});

class TodayFreeSlotsNotifier extends AsyncNotifier<List<OfficeSlot>> {
  @override
  Future<List<OfficeSlot>> build() async {
    return ref.watch(repositoryProvider).fetchTodayFreeSlots();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => ref.read(repositoryProvider).fetchTodayFreeSlots());
  }
}

final todayFreeSlotsProvider = AsyncNotifierProvider<TodayFreeSlotsNotifier, List<OfficeSlot>>(
  TodayFreeSlotsNotifier.new,
);

/// Tracks user-selected consecutive 5-minute slot IDs for a booking flow.
class SelectedSlotIdsNotifier extends Notifier<List<String>> {
  @override
  List<String> build() => const [];

  void setSlots(List<String> ids) => state = List.unmodifiable(ids);

  void toggleSlot(String id) {
    if (state.contains(id)) {
      state = state.where((e) => e != id).toList();
    } else {
      state = [...state, id];
    }
  }

  void clear() => state = const [];
}

final selectedSlotIdsProvider = NotifierProvider<SelectedSlotIdsNotifier, List<String>>(
  SelectedSlotIdsNotifier.new,
);
