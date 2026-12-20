import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_constants.dart';
import '../../core/app_theme.dart';
import '../../models/booking.dart';
import '../../state/bookings_provider.dart';
import '../../state/notifications_provider.dart';
import '../../state/profile_provider.dart';
import '../../state/slots_provider.dart';
import '../../widgets/booking_card.dart';
import '../../widgets/kiwi_app_bar.dart';
import '../../widgets/section_header.dart';

/// Screen 4: Main Dashboard rendered inside the persistent bottom-navigation ShellRoute.
class HomeShellScreen extends ConsumerWidget {
  const HomeShellScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unreadCount = ref.watch(notificationsProvider).value?.where((n) => !n.isRead).length ?? 0;
    final profile = ref.watch(studentProfileProvider);
    final freeToday = ref.watch(todayFreeSlotsProvider).value?.length ?? 0;
    final bookings = ref.watch(bookingsProvider).value ?? const [];
    final nextSession = ref.watch(nextUpcomingBookingProvider);
    final upcoming = bookings
        .where((b) => b.status == BookingStatus.confirmed || b.status == BookingStatus.checkedIn)
        .toList();

    return Scaffold(
      appBar: KiwiAppBar(
        title: AppConstants.appName,
        isRootTab: true,
        showHomeAction: false,
        actions: [
          IconButton(
            tooltip: 'Professor Portal',
            onPressed: () => context.pushNamed(AppRoutes.professorPortal),
            icon: const Icon(Icons.badge_outlined),
          ),
          IconButton(
            tooltip: 'Notifications',
            onPressed: () => context.pushNamed(AppRoutes.notifications),
            icon: Badge(
              isLabelVisible: unreadCount > 0,
              label: Text('$unreadCount'),
              child: const Icon(Icons.notifications_outlined),
            ),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.pushNamed(AppRoutes.settings),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(todayFreeSlotsProvider);
          await ref.read(bookingsProvider.notifier).refresh();
        },
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: Theme.of(context).brightness == Brightness.dark
                  ? [
                      Theme.of(context).colorScheme.surface,
                      Theme.of(context).colorScheme.surfaceContainerLowest,
                    ]
                  : const [Color(0xFFEEF3FF), AppTheme.warmSurface],
              begin: Alignment.topCenter,
              end: Alignment.center,
            ),
          ),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppTheme.navyPrimary, Color(0xFF214286)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.navyPrimary.withValues(alpha: 0.2),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Hello, ${profile.fullName.split(' ').first} (${profile.cohort})',
                                style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w800),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '$freeToday five-minute slots open today',
                                style: const TextStyle(color: Colors.white70, fontSize: 13),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Image.asset(
                            'assets/images/onboarding_slots.jpg',
                            width: 68,
                            height: 68,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: AppTheme.navyPrimary,
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
                            ),
                            onPressed: () => context.pushNamed(AppRoutes.todayFreeSlots),
                            icon: const Icon(Icons.bolt, size: 17),
                            label: const Text('Free 5-Min', maxLines: 1, overflow: TextOverflow.ellipsis),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: const BorderSide(color: Colors.white54),
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
                            ),
                            onPressed: () => context.pushNamed(AppRoutes.aiHub),
                            icon: const Icon(Icons.auto_awesome, size: 17),
                            label: const Text('AI Prep Hub', maxLines: 1, overflow: TextOverflow.ellipsis),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (nextSession != null) ...[
                Card(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? AppTheme.skyAccent.withValues(alpha: 0.18)
                      : const Color(0xFFE0F2FE),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const CircleAvatar(
                              radius: 18,
                              backgroundColor: AppTheme.skyAccent,
                              foregroundColor: Colors.white,
                              child: Icon(Icons.timer_outlined, size: 20),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Next: ${nextSession.instructorName}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                                  ),
                                  Text(
                                    '${nextSession.room} · ${nextSession.timeRange} (${nextSession.durationMinutes}m)',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: () => context.pushNamed(
                              AppRoutes.bookingCheckIn,
                              pathParameters: {'bookingId': nextSession.id},
                            ),
                            icon: const Icon(Icons.login_rounded, size: 18),
                            label: const Text('Check In & Start Timer'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
              ],
              SectionHeader(
                title: 'Quick Actions',
                actionLabel: 'All Instructors',
                onAction: () => context.goNamed(AppRoutes.instructors),
              ),
              const SizedBox(height: 8),
              GridView.extent(
                maxCrossAxisExtent: 260,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 2.35,
                children: [
                  _QuickActionCard(
                    icon: Icons.mark_email_read_outlined,
                    color: AppTheme.indigoSoft,
                    label: 'Ask Time',
                    onTap: () => context.goNamed(AppRoutes.requests),
                  ),
                  _QuickActionCard(
                    icon: Icons.alarm_outlined,
                    color: AppTheme.tealAccent,
                    label: 'Slot Alerts',
                    onTap: () => context.pushNamed(AppRoutes.reminders),
                  ),
                  _QuickActionCard(
                    icon: Icons.favorite_border_rounded,
                    color: AppTheme.crimsonDanger,
                    label: 'Favorites',
                    onTap: () => context.pushNamed(AppRoutes.favoriteInstructors),
                  ),
                  _QuickActionCard(
                    icon: Icons.search_rounded,
                    color: AppTheme.emeraldSuccess,
                    label: 'Find Professor',
                    onTap: () => context.pushNamed(AppRoutes.instructorSearch),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              SectionHeader(
                title: 'Upcoming Bookings (${upcoming.length})',
                actionLabel: 'See all',
                onAction: () => context.goNamed(AppRoutes.bookings),
              ),
              if (upcoming.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        const Text('No upcoming slots booked yet.'),
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: () => context.goNamed(AppRoutes.instructors),
                          child: const Text('Find an instructor'),
                        ),
                      ],
                    ),
                  ),
                )
              else
                ...upcoming.take(3).map(
                      (b) => BookingCard(
                        booking: b,
                        onTap: () => context.pushNamed(
                          AppRoutes.bookingDetail,
                          pathParameters: {'bookingId': b.id},
                        ),
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.icon,
    required this.color,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: color.withValues(alpha: 0.08),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: color.withValues(alpha: 0.22)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: color.withValues(alpha: 0.16),
                child: Icon(icon, color: color, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
