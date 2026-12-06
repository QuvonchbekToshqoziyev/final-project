import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_constants.dart';
import '../../state/instructors_provider.dart';
import '../../widgets/async_state_view.dart';
import '../../widgets/kiwi_app_bar.dart';

/// Screen 14: Room directions screen taking [roomNumber] route parameter.
class RoomFinderScreen extends ConsumerWidget {
  const RoomFinderScreen({super.key, required this.roomNumber});

  final String roomNumber;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roomAsync = ref.watch(campusRoomByNumberProvider(roomNumber));
    final instructors = ref.watch(allInstructorsProvider).value ?? const [];
    final matchingInstructors = instructors.where((i) => i.room == roomNumber).toList();

    return Scaffold(
      appBar: KiwiAppBar(title: 'Find $roomNumber'),
      body: AsyncStateView(
        value: roomAsync,
        isEmpty: (r) => r == null,
        onRetry: () => ref.invalidate(campusRoomByNumberProvider(roomNumber)),
        emptyTitle: 'Room details unavailable',
        builder: (room) {
          final r = room!;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        r.roomNumber,
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 6),
                      Text('${r.building} · Floor ${r.floor} · ${r.wing}'),
                      const Divider(height: 24),
                      const Text('Walking Directions', style: TextStyle(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 6),
                      Text(r.landmarks),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text('Instructors in this room', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              ...matchingInstructors.map(
                (inst) => Card(
                  child: ListTile(
                    title: Text(inst.name),
                    subtitle: Text('${inst.subject} · ${inst.officeHoursSummary}'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.pushNamed(
                      AppRoutes.instructorDetail,
                      pathParameters: {'instructorId': inst.id},
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
