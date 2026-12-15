import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_constants.dart';
import '../../core/app_theme.dart';
import '../../state/instructors_provider.dart';
import '../../state/slots_provider.dart';
import '../../widgets/async_state_view.dart';
import '../../widgets/kiwi_app_bar.dart';

/// Screen 13: Campus buildings & faculty rooms directory solving the survey's
/// "sometimes I couldn't find the professor or office-hours info" finding.
class CampusMapScreen extends ConsumerWidget {
  const CampusMapScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roomsAsync = ref.watch(campusRoomsProvider);
    final selectedBuilding = ref.watch(selectedCampusBuildingProvider);
    final selectedFloor = ref.watch(selectedCampusFloorProvider);
    final spaceFilter = ref.watch(selectedSpaceFilterProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: KiwiAppBar(title: 'Campus Buildings & Rooms'),
      body: AsyncStateView(
        value: roomsAsync,
        onRetry: () => ref.invalidate(campusRoomsProvider),
        emptyTitle: 'No campus rooms loaded',
        builder: (rooms) {
          final buildings = rooms.map((r) => r.building).toSet().toList()..sort();
          final buildingScoped = selectedBuilding == null
              ? rooms
              : rooms.where((r) => r.building == selectedBuilding).toList();
          final floors = buildingScoped.map((r) => r.floor).toSet().toList()..sort();
          final filteredRooms = buildingScoped.where((r) {
            if (selectedFloor != null && r.floor != selectedFloor) return false;
            if (spaceFilter == 'office' && r.isCommonArea) return false;
            if (spaceFilter == 'common' && !r.isCommonArea) return false;
            return true;
          }).toList();

          return Column(
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                child: Row(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: const Text('All Buildings'),
                        selected: selectedBuilding == null,
                        onSelected: (_) {
                          ref.read(selectedCampusBuildingProvider.notifier).selectBuilding(null);
                          ref.read(selectedCampusFloorProvider.notifier).selectFloor(null);
                        },
                      ),
                    ),
                    for (final b in buildings)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(b),
                          selected: selectedBuilding == b,
                          onSelected: (_) {
                            ref.read(selectedCampusBuildingProvider.notifier).selectBuilding(b);
                            ref.read(selectedCampusFloorProvider.notifier).selectFloor(null);
                          },
                        ),
                      ),
                  ],
                ),
              ),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                child: Row(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: const Text('All Floors'),
                        selected: selectedFloor == null,
                        onSelected: (_) =>
                            ref.read(selectedCampusFloorProvider.notifier).selectFloor(null),
                      ),
                    ),
                    for (final floor in floors)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text('Floor $floor'),
                          selected: selectedFloor == floor,
                          onSelected: (_) =>
                              ref.read(selectedCampusFloorProvider.notifier).selectFloor(floor),
                        ),
                      ),
                    const SizedBox(width: 4),
                    for (final entry in const [
                      ('all', 'All Spaces'),
                      ('office', 'Offices'),
                      ('common', 'Common Areas'),
                    ])
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(entry.$2),
                          selected: spaceFilter == entry.$1,
                          onSelected: (_) =>
                              ref.read(selectedSpaceFilterProvider.notifier).selectFilter(entry.$1),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filteredRooms.length + 1,
                  itemBuilder: (context, idx) {
                    if (idx == 0) {
                      return Card(
                        margin: const EdgeInsets.only(bottom: 14),
                        color: isDark
                            ? AppTheme.amberWarning.withValues(alpha: 0.16)
                            : const Color(0xFFFFF6E6),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.asset(
                                  'assets/images/onboarding_rooms.jpg',
                                  width: 74,
                                  height: 74,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              const SizedBox(width: 12),
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Campus & Room Navigator',
                                        style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                                    SizedBox(height: 4),
                                    Text(
                                      'Filter by building, floor, or common area for step-by-step directions.',
                                      style: TextStyle(fontSize: 12),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }
                    final room = filteredRooms[idx - 1];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: room.isCommonArea
                              ? AppTheme.tealAccent.withValues(alpha: isDark ? 0.25 : 0.14)
                              : (isDark
                                  ? AppTheme.amberWarning.withValues(alpha: 0.25)
                                  : const Color(0xFFFEF3C7)),
                          foregroundColor: room.isCommonArea
                              ? AppTheme.tealAccent
                              : (isDark ? const Color(0xFFFBBF24) : const Color(0xFFB45309)),
                          child: Text('F${room.floor}', style: const TextStyle(fontWeight: FontWeight.w700)),
                        ),
                        title: Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${room.roomNumber} · ${room.building}',
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ),
                          ],
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${room.spaceLabel} · ${room.wing}'),
                            Text(room.landmarks, maxLines: 2, overflow: TextOverflow.ellipsis),
                          ],
                        ),
                        isThreeLine: true,
                        trailing: const Icon(Icons.directions),
                        onTap: () => context.pushNamed(
                          AppRoutes.roomFinder,
                          pathParameters: {'roomNumber': room.roomNumber},
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
