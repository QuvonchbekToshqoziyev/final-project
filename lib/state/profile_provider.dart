import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/student_profile.dart';
import 'app_dependencies_provider.dart';

class StudentProfileNotifier extends Notifier<StudentProfile> {
  @override
  StudentProfile build() {
    return ref.watch(preferencesServiceProvider).loadProfile();
  }

  Future<void> saveProfile(StudentProfile profile) async {
    await ref.read(preferencesServiceProvider).saveProfile(profile);
    state = profile;
  }

  Future<void> updateDefaultDuration(int minutes) async {
    final updated = state.copyWith(defaultSlotMinutes: minutes);
    await saveProfile(updated);
  }
}

final studentProfileProvider = NotifierProvider<StudentProfileNotifier, StudentProfile>(
  StudentProfileNotifier.new,
);
