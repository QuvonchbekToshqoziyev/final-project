import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/date_time_utils.dart';
import '../models/office_slot.dart';
import 'app_dependencies_provider.dart';

/// Finds [blockCount] contiguous unbooked 5-minute slots on the same date starting at [anchor].
List<OfficeSlot>? findContiguousWindow(
  List<OfficeSlot> daySlots,
  OfficeSlot anchor,
  int blockCount,
) {
  if (anchor.isBooked || blockCount < 1 || blockCount > 4) return null;
  final available = daySlots.where((s) => !s.isBooked && s.date == anchor.date).toList()
    ..sort((a, b) => DateTimeUtils.toMinutes(a.startTime).compareTo(DateTimeUtils.toMinutes(b.startTime)));
  final startIdx = available.indexWhere((s) => s.id == anchor.id);
  if (startIdx == -1 || startIdx + blockCount > available.length) return null;
  final window = available.sublist(startIdx, startIdx + blockCount);
  return OfficeSlot.areConsecutive(window) ? window : null;
}

class SelectedCampusFloorNotifier extends Notifier<int?> {
  @override
  int? build() => null;

  void selectFloor(int? floor) => state = floor;
}

final selectedCampusFloorProvider = NotifierProvider<SelectedCampusFloorNotifier, int?>(
  SelectedCampusFloorNotifier.new,
);

class SelectedCampusBuildingNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void selectBuilding(String? building) => state = building;
}

final selectedCampusBuildingProvider = NotifierProvider<SelectedCampusBuildingNotifier, String?>(
  SelectedCampusBuildingNotifier.new,
);

class SelectedSpaceFilterNotifier extends Notifier<String> {
  @override
  String build() => 'all';

  void selectFilter(String filter) => state = filter;
}

final selectedSpaceFilterProvider = NotifierProvider<SelectedSpaceFilterNotifier, String>(
  SelectedSpaceFilterNotifier.new,
);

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
