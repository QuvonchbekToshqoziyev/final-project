/// Static form validators used across booking, setup, request, and reminder forms.
class AppValidators {
  AppValidators._();

  static String? requiredField(String? value, {String fieldName = 'This field'}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required.';
    }
    return null;
  }

  static String? bookingReason(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'Please enter a reason for your office-hour visit.';
    }
    if (text.length < 10) {
      return 'Reason must be at least 10 characters (${text.length}/10).';
    }
    return null;
  }

  static String? studentId(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'Student ID is required.';
    }
    if (text.length < 4) {
      return 'Enter a valid student ID (at least 4 characters).';
    }
    return null;
  }

  static String? universityEmail(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'Email address is required.';
    }
    if (!text.contains('@') || !text.contains('.')) {
      return 'Enter a valid email address.';
    }
    return null;
  }

  static String? preferredTime(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'Preferred time is required (e.g., 14:30).';
    }
    final pattern = RegExp(r'^\d{2}:\d{2}$');
    if (!pattern.hasMatch(text)) {
      return 'Use HH:MM format (e.g., 14:30).';
    }
    return null;
  }
}
