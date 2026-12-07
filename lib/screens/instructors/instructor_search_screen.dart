import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_constants.dart';
import '../../state/instructors_provider.dart';
import '../../widgets/async_state_view.dart';
import '../../widgets/instructor_card.dart';
import '../../widgets/kiwi_app_bar.dart';

/// Screen 7: Advanced search & department/availability filter for instructors.
class InstructorSearchScreen extends ConsumerStatefulWidget {
  const InstructorSearchScreen({super.key});

  @override
  ConsumerState<InstructorSearchScreen> createState() => _InstructorSearchScreenState();
}

class _InstructorSearchScreenState extends ConsumerState<InstructorSearchScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _selectedDepartment = 'All';
  bool _onlyAvailableNow = false;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final allAsync = ref.watch(allInstructorsProvider);

    return Scaffold(
      appBar: KiwiAppBar(title: 'Search Instructors'),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  controller: _searchCtrl,
                  decoration: InputDecoration(
                    hintText: 'Search by name, subject, or room (e.g. 305)...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchCtrl.text.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() {});
                            },
                          ),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      FilterChip(
                        label: const Text('Available Now'),
                        selected: _onlyAvailableNow,
                        onSelected: (v) => setState(() => _onlyAvailableNow = v),
                      ),
                      const SizedBox(width: 8),
                      ...AppConstants.departments.map(
                        (dept) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(dept),
                            selected: _selectedDepartment == dept,
                            onSelected: (_) => setState(() => _selectedDepartment = dept),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: AsyncStateView(
              value: allAsync,
              onRetry: () => ref.invalidate(allInstructorsProvider),
              builder: (list) {
                final q = _searchCtrl.text.trim().toLowerCase();
                final filtered = list.where((i) {
                  if (_onlyAvailableNow && i.presenceStatus != 'available') return false;
                  if (_selectedDepartment != 'All' && i.department != _selectedDepartment) return false;
                  if (q.isNotEmpty) {
                    return i.name.toLowerCase().contains(q) ||
                        i.subject.toLowerCase().contains(q) ||
                        i.room.toLowerCase().contains(q);
                  }
                  return true;
                }).toList();

                if (filtered.isEmpty) {
                  return const Center(child: Text('No matching instructors found.'));
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: filtered.length,
                  itemBuilder: (context, idx) {
                    final inst = filtered[idx];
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
