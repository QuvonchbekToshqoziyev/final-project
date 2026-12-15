import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_constants.dart';
import '../../core/app_theme.dart';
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
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              r.roomNumber,
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
                            ),
                          ),
                          Chip(
                            label: Text(r.spaceLabel),
                            backgroundColor: (r.isCommonArea ? AppTheme.tealAccent : AppTheme.skyAccent)
                                .withValues(alpha: 0.14),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text('${r.building} · Floor ${r.floor} · ${r.wing}'),
                      const Divider(height: 24),
                      const Text('Quick Navigation Guide', style: TextStyle(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 10),
                      _NavStep(icon: Icons.apartment, step: '1. Building', detail: r.building),
                      _NavStep(icon: Icons.stairs_outlined, step: '2. Level & Wing', detail: 'Floor ${r.floor} · ${r.wing}'),
                      _NavStep(icon: Icons.place_outlined, step: '3. Landmarks', detail: r.landmarks),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                r.isCommonArea ? 'Open Meeting / Study Space' : 'Instructors in this room',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              if (r.isCommonArea && matchingInstructors.isEmpty)
                const Card(
                  child: ListTile(
                    leading: Icon(Icons.groups_outlined),
                    title: Text('Shared Common Area'),
                    subtitle: Text('Available as an alternative spot for 5-minute office-hour meetups.'),
                  ),
                ),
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

class _NavStep extends StatelessWidget {
  const _NavStep({required this.icon, required this.step, required this.detail});

  final IconData icon;
  final String step;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppTheme.skyAccent),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(step, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
                Text(detail),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
