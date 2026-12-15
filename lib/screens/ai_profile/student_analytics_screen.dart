import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_theme.dart';
import '../../state/analytics_provider.dart';
import '../../widgets/kiwi_app_bar.dart';

/// Screen 36: Personal office-hours analytics comparing app speed vs 5-6h email survey baseline.
class StudentAnalyticsScreen extends ConsumerWidget {
  const StudentAnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(analyticsSummaryProvider);

    return Scaffold(
      appBar: KiwiAppBar(title: 'Office-Hours Analytics'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: AppTheme.navyPrimary,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Time Saved vs Email Baseline',
                    style: TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '~${stats.estimatedHoursSaved.toStringAsFixed(0)} hours saved',
                    style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Based on our midterm survey showing 5–6 hours average wait per email thread.',
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          GridView.extent(
            maxCrossAxisExtent: 260,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.22,
            children: [
              _StatCard('Total Bookings', '${stats.totalBookings}', Icons.calendar_month),
              _StatCard('5-Min Quick Slots', '${stats.fiveMinuteBookingsCount}', Icons.bolt),
              _StatCard('Confirmed / Active', '${stats.confirmedCount}', Icons.check_circle_outline),
              _StatCard('Booked Minutes', '${stats.totalBookedMinutes} min', Icons.timer),
              _StatCard('Custom Requests', '${stats.requestsCount}', Icons.forward_to_inbox),
              _StatCard('Session Reviews', '${stats.reviewsCount}', Icons.star_outline),
            ],
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.emoji_events_outlined, color: AppTheme.amberWarning),
              title: const Text('Most Visited Instructor'),
              subtitle: Text(stats.topInstructorName, style: const TextStyle(fontWeight: FontWeight.w700)),
            ),
          ),
          if (stats.instructorBreakdown.isNotEmpty) ...[
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Time by Instructor',
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                    ),
                    const SizedBox(height: 12),
                    for (final row in stats.instructorBreakdown) ...[
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              row.instructorName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                          Text('${row.minutes}m (${row.sessions}x)',
                              style: Theme.of(context).textTheme.bodySmall),
                        ],
                      ),
                      const SizedBox(height: 4),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: row.share,
                          minHeight: 7,
                          color: AppTheme.skyAccent,
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard(this.label, this.value, this.icon);

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: AppTheme.skyAccent, size: 22),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
