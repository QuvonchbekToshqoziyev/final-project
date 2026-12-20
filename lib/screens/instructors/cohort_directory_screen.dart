import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_constants.dart';
import '../../state/instructors_provider.dart';
import '../../widgets/async_state_view.dart';
import '../../widgets/instructor_card.dart';
import '../../widgets/kiwi_app_bar.dart';

/// Screen 6: Combined Cohort & Department directory accepting [cohortCode] route argument.
class CohortDirectoryScreen extends ConsumerStatefulWidget {
  const CohortDirectoryScreen({super.key, required this.cohortCode});

  final String cohortCode;

  @override
  ConsumerState<CohortDirectoryScreen> createState() => _CohortDirectoryScreenState();
}

class _CohortDirectoryScreenState extends ConsumerState<CohortDirectoryScreen> {
  String _selectedDepartment = 'All';

  @override
  Widget build(BuildContext context) {
    final cohortsAsync = ref.watch(cohortsProvider);
    final instructorsAsync = ref.watch(allInstructorsProvider);
    final cohortCode = widget.cohortCode;

    return Scaffold(
      appBar: KiwiAppBar(title: '$cohortCode · Faculty Directory'),
      body: AsyncStateView(
        value: instructorsAsync,
        onRetry: () => ref.invalidate(allInstructorsProvider),
        builder: (all) {
          final filtered = all.where((i) {
            final matchesCohort = i.cohorts.contains(cohortCode);
            final matchesDept = _selectedDepartment == 'All' || i.department == _selectedDepartment;
            return matchesCohort && matchesDept;
          }).toList();
          final cohortInfo = cohortsAsync.value?.where((c) => c.code == cohortCode).firstOrNull;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: AppConstants.cohorts.where((c) => c != 'All').map((code) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(code),
                        selected: code == cohortCode,
                        onSelected: (_) => context.pushReplacementNamed(
                          AppRoutes.cohortDirectory,
                          pathParameters: {'cohortCode': code},
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: AppConstants.departments.map((dept) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(dept),
                        selected: dept == _selectedDepartment,
                        onSelected: (_) => setState(() => _selectedDepartment = dept),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 12),
              if (cohortInfo != null)
                Card(
                  margin: const EdgeInsets.only(bottom: 14),
                  child: ListTile(
                    leading: const Icon(Icons.groups_rounded),
                    title: Text(cohortInfo.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text('${cohortInfo.department} · ${cohortInfo.studentCount} students'),
                  ),
                ),
              if (filtered.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: Text('No instructors match this cohort & department.')),
                )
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
