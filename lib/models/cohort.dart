/// Represents a university student cohort (e.g., SE-24, CS-24).
class Cohort {
  const Cohort({
    required this.code,
    required this.title,
    required this.department,
    required this.studentCount,
  });

  final String code;
  final String title;
  final String department;
  final int studentCount;

  factory Cohort.fromJson(Map<String, dynamic> json) {
    return Cohort(
      code: json['code'] as String,
      title: json['title'] as String,
      department: json['department'] as String,
      studentCount: (json['student_count'] as num?)?.toInt() ?? 30,
    );
  }

  Map<String, dynamic> toJson() => {
        'code': code,
        'title': title,
        'department': department,
        'student_count': studentCount,
      };
}
