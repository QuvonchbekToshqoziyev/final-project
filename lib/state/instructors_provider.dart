import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/campus_room.dart';
import '../models/cohort.dart';
import '../models/instructor.dart';
import 'app_dependencies_provider.dart';

class SelectedCohortNotifier extends Notifier<String> {
  @override
  String build() => 'All';

  void select(String cohort) => state = cohort;
}

final selectedCohortProvider = NotifierProvider<SelectedCohortNotifier, String>(
  SelectedCohortNotifier.new,
);

class InstructorSearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void setQuery(String query) => state = query;
}

final instructorSearchQueryProvider = NotifierProvider<InstructorSearchQueryNotifier, String>(
  InstructorSearchQueryNotifier.new,
);

class InstructorsNotifier extends AsyncNotifier<List<Instructor>> {
  @override
  Future<List<Instructor>> build() async {
    final cohort = ref.watch(selectedCohortProvider);
    final query = ref.watch(instructorSearchQueryProvider);
    return ref.watch(repositoryProvider).fetchInstructors(cohort: cohort, search: query);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() {
      final cohort = ref.read(selectedCohortProvider);
      final query = ref.read(instructorSearchQueryProvider);
      return ref.read(repositoryProvider).fetchInstructors(cohort: cohort, search: query);
    });
  }
}

final instructorsProvider = AsyncNotifierProvider<InstructorsNotifier, List<Instructor>>(
  InstructorsNotifier.new,
);

final allInstructorsProvider = FutureProvider<List<Instructor>>((ref) async {
  return ref.watch(repositoryProvider).fetchInstructors();
});

final instructorByIdProvider = FutureProvider.family<Instructor, String>((ref, id) async {
  return ref.watch(repositoryProvider).fetchInstructorById(id);
});

final cohortsProvider = FutureProvider<List<Cohort>>((ref) async {
  return ref.watch(repositoryProvider).fetchCohorts();
});

final campusRoomsProvider = FutureProvider<List<CampusRoom>>((ref) async {
  return ref.watch(repositoryProvider).fetchRooms();
});

final campusRoomByNumberProvider = FutureProvider.family<CampusRoom?, String>((ref, roomNumber) async {
  return ref.watch(repositoryProvider).fetchRoom(roomNumber);
});

class FavoriteIdsNotifier extends AsyncNotifier<Set<String>> {
  @override
  Future<Set<String>> build() {
    return ref.watch(repositoryProvider).getFavoriteIds();
  }

  Future<void> toggle(String instructorId) async {
    await ref.read(repositoryProvider).toggleFavorite(instructorId);
    state = AsyncData(await ref.read(repositoryProvider).getFavoriteIds());
  }
}

final favoriteIdsProvider = AsyncNotifierProvider<FavoriteIdsNotifier, Set<String>>(
  FavoriteIdsNotifier.new,
);
