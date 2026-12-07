import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_constants.dart';
import '../../state/instructors_provider.dart';
import '../../widgets/async_state_view.dart';
import '../../widgets/instructor_card.dart';
import '../../widgets/kiwi_app_bar.dart';

/// Screen 8: Department faculty overview accepting [department] route parameter.
class DepartmentOverviewScreen extends ConsumerWidget {
  const DepartmentOverviewScreen({super.key, required this.department});

  final String department;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final instructorsAsync = ref.watch(allInstructorsProvider);

    return Scaffold(
      appBar: KiwiAppBar(title: department),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(12),
            child: Row(
              children: AppConstants.departments.where((d) => d != 'All').map((dept) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(dept),
                    selected: dept == department,
                    onSelected: (_) => context.pushReplacementNamed(
                      AppRoutes.departmentOverview,
                      pathParameters: {'department': dept},
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: AsyncStateView(
              value: instructorsAsync,
              onRetry: () => ref.invalidate(allInstructorsProvider),
              builder: (list) {
                final matches = list.where((i) => i.department == department).toList();
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: matches.length,
                  itemBuilder: (context, idx) {
                    final inst = matches[idx];
                    return InstructorCard(
                      instructor: inst,
                      onTap: () => context.pushNamed(
                        AppRoutes.instructorDetail,
                        pathParameters: {'instructorId': inst.id},
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
