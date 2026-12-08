import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/app_constants.dart';
import '../models/booking.dart';
import 'bookings_provider.dart';
import 'requests_provider.dart';
import 'reviews_provider.dart';

class InstructorAnalyticsRow {
  const InstructorAnalyticsRow({
    required this.instructorName,
    required this.minutes,
    required this.sessions,
    required this.share,
  });

  final String instructorName;
  final int minutes;
  final int sessions;
  final double share;
}

class AnalyticsSummary {
  const AnalyticsSummary({
    required this.totalBookings,
    required this.confirmedCount,
    required this.completedCount,
    required this.cancelledCount,
    required this.fiveMinuteBookingsCount,
    required this.totalBookedMinutes,
    required this.estimatedHoursSaved,
    required this.requestsCount,
    required this.reviewsCount,
    required this.topInstructorName,
    required this.instructorBreakdown,
  });

  final int totalBookings;
  final int confirmedCount;
  final int completedCount;
  final int cancelledCount;
  final int fiveMinuteBookingsCount;
  final int totalBookedMinutes;
  final double estimatedHoursSaved;
  final int requestsCount;
  final int reviewsCount;
  final String topInstructorName;
  final List<InstructorAnalyticsRow> instructorBreakdown;
}

final analyticsSummaryProvider = Provider<AnalyticsSummary>((ref) {
  final bookings = ref.watch(bookingsProvider).value ?? const [];
  final requests = ref.watch(requestsProvider).value ?? const [];
  final reviews = ref.watch(reviewsProvider).value ?? const [];

  var confirmed = 0;
  var completed = 0;
  var cancelled = 0;
  var fiveMinCount = 0;
  var totalMins = 0;
  final countsByInstructor = <String, int>{};
  final minutesByInstructor = <String, int>{};

  for (final b in bookings) {
    switch (b.status) {
      case BookingStatus.confirmed:
      case BookingStatus.checkedIn:
        confirmed++;
      case BookingStatus.completed:
        completed++;
      case BookingStatus.cancelled:
        cancelled++;
    }
    if (b.durationMinutes == 5) fiveMinCount++;
    if (b.status != BookingStatus.cancelled) {
      totalMins += b.durationMinutes;
      countsByInstructor[b.instructorName] = (countsByInstructor[b.instructorName] ?? 0) + 1;
      minutesByInstructor[b.instructorName] =
          (minutesByInstructor[b.instructorName] ?? 0) + b.durationMinutes;
    }
  }

  final breakdown = minutesByInstructor.entries.map((entry) {
    final share = totalMins > 0 ? entry.value / totalMins : 0.0;
    return InstructorAnalyticsRow(
      instructorName: entry.key,
      minutes: entry.value,
      sessions: countsByInstructor[entry.key] ?? 0,
      share: share.clamp(0.0, 1.0),
    );
  }).toList()
    ..sort((a, b) => b.minutes.compareTo(a.minutes));

  final topInstructor = breakdown.isEmpty ? 'None yet' : breakdown.first.instructorName;
  final activeBookings = bookings.where((b) => b.status != BookingStatus.cancelled).length;
  final savedHours = activeBookings * AppConstants.baselineEmailReplyHours.toDouble();

  return AnalyticsSummary(
    totalBookings: bookings.length,
    confirmedCount: confirmed,
    completedCount: completed,
    cancelledCount: cancelled,
    fiveMinuteBookingsCount: fiveMinCount,
    totalBookedMinutes: totalMins,
    estimatedHoursSaved: savedHours,
    requestsCount: requests.length,
    reviewsCount: reviews.length,
    topInstructorName: topInstructor,
    instructorBreakdown: breakdown,
  );
});
