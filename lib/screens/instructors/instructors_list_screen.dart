import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_constants.dart';
import '../../state/instructors_provider.dart';
import '../../widgets/async_state_view.dart';
import '../../widgets/instructor_card.dart';
import '../../widgets/kiwi_app_bar.dart';

/// Screen 5: Instructors list with cohort chips, search shortcut, and REST loading/error/empty states.
class InstructorsListScreen extends ConsumerWidget {
  const InstructorsListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedCohort = ref.watch(selectedCohortProvider);
    final instructorsAsync = ref.watch(instructorsProvider);
    final favoriteIds = ref.watch(favoriteIdsProvider).value ?? const <String>{};

    return Scaffold(
      appBar: KiwiAppBar(
        title: 'Instructors',
        isRootTab: true,
        actions: [
          IconButton(
            tooltip: 'Advanced Search',
            icon: const Icon(Icons.search),
            onPressed: () => context.pushNamed(AppRoutes.instructorSearch),
          ),
          IconButton(
            tooltip: 'Favorites',
            icon: const Icon(Icons.favorite_outline),
            onPressed: () => context.pushNamed(AppRoutes.favoriteInstructors),
          ),
        ],
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: AppConstants.cohorts.map((cohort) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(cohort),
                    selected: selectedCohort == cohort,
                    onSelected: (_) {
                      ref.read(selectedCohortProvider.notifier).select(cohort);
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (selectedCohort != 'All')
                    ActionChip(
                      avatar: const Icon(Icons.groups_outlined, size: 16),
                      label: Text('$selectedCohort Directory'),
                      onPressed: () => context.pushNamed(
                        AppRoutes.cohortDirectory,
                        pathParameters: {'cohortCode': selectedCohort},
                      ),
                    ),
                  ActionChip(
                    avatar: const Icon(Icons.filter_list_outlined, size: 16),
                    label: const Text('Cohort & Dept Filter'),
                    onPressed: () => context.pushNamed(
                      AppRoutes.cohortDirectory,
                      pathParameters: {'cohortCode': selectedCohort == 'All' ? 'SE-24' : selectedCohort},
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: AsyncStateView(
              value: instructorsAsync,
              onRetry: () => ref.read(instructorsProvider.notifier).refresh(),
              emptyTitle: 'No instructors found',
              emptySubtitle: 'Try selecting All cohorts or clearing your search filter.',
              builder: (list) => ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: list.length,
                itemBuilder: (context, index) {
                  final inst = list[index];
                  return InstructorCard(
                    instructor: inst,
                    isFavorite: favoriteIds.contains(inst.id),
                    onToggleFavorite: () => ref.read(favoriteIdsProvider.notifier).toggle(inst.id),
                    onTap: () => context.pushNamed(
                      AppRoutes.instructorDetail,
                      pathParameters: {'instructorId': inst.id},
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
