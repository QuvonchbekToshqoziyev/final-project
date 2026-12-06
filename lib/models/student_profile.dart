/// Persisted profile of the student using the app.
class StudentProfile {
  const StudentProfile({
    required this.fullName,
    required this.studentId,
    required this.cohort,
    required this.email,
    this.defaultSlotMinutes = 5,
  });

  final String fullName;
  final String studentId;
  final String cohort;
  final String email;
  final int defaultSlotMinutes;

  static const StudentProfile guest = StudentProfile(
    fullName: 'Quvonchbek Tohqoziyev',
    studentId: '240110',
    cohort: 'SE-24',
    email: 'quvonchbek@newuu.uz',
    defaultSlotMinutes: 5,
  );

  StudentProfile copyWith({
    String? fullName,
    String? studentId,
    String? cohort,
    String? email,
    int? defaultSlotMinutes,
  }) {
    return StudentProfile(
      fullName: fullName ?? this.fullName,
      studentId: studentId ?? this.studentId,
      cohort: cohort ?? this.cohort,
      email: email ?? this.email,
      defaultSlotMinutes: defaultSlotMinutes ?? this.defaultSlotMinutes,
    );
  }
}
