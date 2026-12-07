import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_constants.dart';
import '../../state/instructors_provider.dart';
import '../../widgets/async_state_view.dart';
import '../../widgets/instructor_card.dart';
import '../../widgets/kiwi_app_bar.dart';

/// Screen 16: Saved favorite instructors persisted in SQLite.
class FavoriteInstructorsScreen extends ConsumerWidget {
  const FavoriteInstructorsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final instructorsAsync = ref.watch(allInstructorsProvider);
    final favIds = ref.watch(favoriteIdsProvider).value ?? const <String>{};

    return Scaffold(
      appBar: KiwiAppBar(title: 'Favorite Instructors'),
      body: AsyncStateView(
        value: instructorsAsync,
        onRetry: () => ref.invalidate(allInstructorsProvider),
        builder: (all) {
          final favs = all.where((i) => favIds.contains(i.id)).toList();
          if (favs.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text('No favorite instructors yet. Tap the heart icon on any instructor card.'),
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: favs.length,
            itemBuilder: (context, idx) {
              final inst = favs[idx];
              return InstructorCard(
                instructor: inst,
                isFavorite: true,
                onToggleFavorite: () => ref.read(favoriteIdsProvider.notifier).toggle(inst.id),
                onTap: () => context.pushNamed(
                  AppRoutes.instructorDetail,
                  pathParameters: {'instructorId': inst.id},
                ),
              );
            },
          );
        },
      ),
    );
  }
}
