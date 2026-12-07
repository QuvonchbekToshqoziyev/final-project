import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_constants.dart';
import '../../state/instructors_provider.dart';
import '../../widgets/async_state_view.dart';
import '../../widgets/instructor_card.dart';
import '../../widgets/kiwi_app_bar.dart';

/// Screen 6: Cohort-specific directory screen accepting [cohortCode] route argument.
class CohortDirectoryScreen extends ConsumerWidget {
  const CohortDirectoryScreen({super.key, required this.cohortCode});

  final String cohortCode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cohortsAsync = ref.watch(cohortsProvider);
    final instructorsAsync = ref.watch(allInstructorsProvider);

    return Scaffold(
      appBar: KiwiAppBar(title: '$cohortCode Cohort Directory'),
      body: AsyncStateView(
        value: instructorsAsync,
        onRetry: () => ref.invalidate(allInstructorsProvider),
        builder: (all) {
          final filtered = all.where((i) => i.cohorts.contains(cohortCode)).toList();
          final cohortInfo = cohortsAsync.value?.where((c) => c.code == cohortCode).firstOrNull;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (cohortInfo != null)
                Card(
                  margin: const EdgeInsets.only(bottom: 14),
                  child: ListTile(
                    leading: const Icon(Icons.school_rounded),
                    title: Text(cohortInfo.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text('${cohortInfo.department} · ${cohortInfo.studentCount} students'),
                  ),
                ),
              if (filtered.isEmpty)
                const Text('No instructors assigned to this cohort yet.')
              else
                ...filtered.map(
                  (inst) => InstructorCard(
                    instructor: inst,
                    onTap: () => context.pushNamed(
                      AppRoutes.instructorDetail,
                      pathParameters: {'instructorId': inst.id},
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
