import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/ai_suggestion.dart';
import 'app_dependencies_provider.dart';

class AiAdviceNotifier extends AsyncNotifier<AiSuggestion?> {
  @override
  Future<AiSuggestion?> build() async => null;

  Future<AiSuggestion?> generate({required String prompt, int? preferredMinutes}) async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard(() async {
      final advice = await ref.read(repositoryProvider).generateAiAdvice(
            prompt: prompt,
            preferredMinutes: preferredMinutes,
          );
      ref.invalidate(aiHistoryProvider);
      return advice;
    });
    state = result;
    return result.value;
  }
}

final aiAdviceProvider = AsyncNotifierProvider<AiAdviceNotifier, AiSuggestion?>(
  AiAdviceNotifier.new,
);

final aiHistoryProvider = FutureProvider<List<AiSuggestion>>((ref) async {
  return ref.watch(repositoryProvider).getAiHistory();
});
