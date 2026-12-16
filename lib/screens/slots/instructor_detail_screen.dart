import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_constants.dart';
import '../../core/app_theme.dart';
import '../../core/date_time_utils.dart';
import '../../state/instructors_provider.dart';
import '../../state/slots_provider.dart';
import '../../widgets/async_state_view.dart';
import '../../widgets/five_min_slot_tile.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/kiwi_app_bar.dart';

/// Screen 9: Instructor detail view with live status, room shortcut, and 5-min slots.
class InstructorDetailScreen extends ConsumerWidget {
  const InstructorDetailScreen({super.key, required this.instructorId});

  final String instructorId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final instructorAsync = ref.watch(instructorByIdProvider(instructorId));
    final slotsAsync = ref.watch(instructorSlotsProvider(instructorId));
    final favoriteIds = ref.watch(favoriteIdsProvider).value ?? const <String>{};
    final isFav = favoriteIds.contains(instructorId);

    return Scaffold(
      appBar: KiwiAppBar(
        title: 'Instructor Detail',
        actions: [
          IconButton(
            tooltip: isFav ? 'Remove Favorite' : 'Save Favorite',
            icon: Icon(isFav ? Icons.favorite : Icons.favorite_border, color: isFav ? Colors.redAccent : null),
            onPressed: () => ref.read(favoriteIdsProvider.notifier).toggle(instructorId),
          ),
        ],
      ),
      body: AsyncStateView(
        value: instructorAsync,
        onRetry: () => ref.invalidate(instructorByIdProvider(instructorId)),
        builder: (inst) {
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
                          CircleAvatar(
                            radius: 28,
                            backgroundColor: AppTheme.navyPrimary,
                            child: Text(
                              inst.initials,
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  inst.name,
                                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                                ),
                                Text('${inst.subject} · ${inst.department}'),
                              ],
                            ),
                          ),
                          StatusBadge.fromStatus(inst.presenceStatus),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(inst.bio),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          ActionChip(
                            avatar: const Icon(Icons.meeting_room_outlined, size: 16),
                            label: Text('${inst.room} (${inst.building})'),
                            onPressed: () => context.pushNamed(
                              AppRoutes.roomFinder,
                              pathParameters: {'roomNumber': inst.room},
                            ),
                          ),
                          ActionChip(
                            avatar: const Icon(Icons.calendar_view_week, size: 16),
                            label: const Text('Weekly Schedule'),
                            onPressed: () => context.pushNamed(
                              AppRoutes.instructorWeekly,
                              pathParameters: {'instructorId': inst.id},
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Upcoming 5-Minute Slots',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              AsyncStateView(
                value: slotsAsync,
                onRetry: () => ref.invalidate(instructorSlotsProvider(instructorId)),
                emptyTitle: 'No slots published',
                emptySubtitle: 'You can send a custom time request instead.',
                builder: (slots) {
                  final firstDay = slots.first.date;
                  final daySlots = slots.where((s) => s.date == firstDay).toList();
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        DateTimeUtils.friendlyDate(firstDay),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 8),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 132,
                          mainAxisSpacing: 8,
                          crossAxisSpacing: 8,
                          mainAxisExtent: 60,
                        ),
                        itemCount: daySlots.length,
                        itemBuilder: (context, idx) {
                          final slot = daySlots[idx];
                          return FiveMinSlotTile(
                            slot: slot,
                            isSelected: false,
                            onTap: () {
                              ref.read(selectedSlotIdsProvider.notifier).setSlots([slot.id]);
                              context.pushNamed(
                                AppRoutes.bookSlot,
                                pathParameters: {
                                  'instructorId': inst.id,
                                  'slotId': slot.id,
                                },
                              );
                            },
                          );
                        },
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.only(top: 12),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () => context.pushNamed(
                          AppRoutes.quickFiveMinBook,
                          pathParameters: {'instructorId': inst.id},
                        ),
                        icon: const Icon(Icons.bolt),
                        label: const Text('Quick 5-Min'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => context.pushNamed(
                          AppRoutes.fiveMinSlotGrid,
                          pathParameters: {'instructorId': inst.id},
                        ),
                        icon: const Icon(Icons.grid_view_rounded),
                        label: const Text('Full Grid'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
