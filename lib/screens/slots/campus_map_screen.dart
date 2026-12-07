import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_constants.dart';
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
    final selectedFloor = ref.watch(selectedCampusFloorProvider);

    return Scaffold(
      appBar: KiwiAppBar(title: 'Campus Buildings & Rooms'),
      body: AsyncStateView(
        value: roomsAsync,
        onRetry: () => ref.invalidate(campusRoomsProvider),
        emptyTitle: 'No campus rooms loaded',
        builder: (rooms) {
          final floors = rooms.map((r) => r.floor).toSet().toList()..sort();
          final filteredRooms = selectedFloor == null
              ? rooms
              : rooms.where((r) => r.floor == selectedFloor).toList();

          return Column(
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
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
                        color: const Color(0xFFFFF6E6),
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
                                    Text('Never Get Lost on Campus',
                                        style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                                    SizedBox(height: 4),
                                    Text('Tap any room below for floor, wing, and walking directions.',
                                        style: TextStyle(fontSize: 12)),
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
                          backgroundColor: const Color(0xFFFEF3C7),
                          foregroundColor: const Color(0xFFB45309),
                          child: Text('F${room.floor}', style: const TextStyle(fontWeight: FontWeight.w700)),
                        ),
                        title: Text('${room.roomNumber} · ${room.building}',
                            style: const TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: Text('${room.wing} · ${room.landmarks}'),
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
