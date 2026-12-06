import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/app_constants.dart';
import '../models/booking.dart';
import 'bookings_provider.dart';
import 'requests_provider.dart';
import 'reviews_provider.dart';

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
    }
  }

  var topInstructor = 'None yet';
  var topCount = 0;
  countsByInstructor.forEach((name, cnt) {
    if (cnt > topCount) {
      topCount = cnt;
      topInstructor = name;
    }
  });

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
  );
});
