import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/app_constants.dart';

/// Persistent bottom navigation shell wrapping all post-onboarding routes so
/// the 5 bottom buttons stay identical and reachable on every screen.
class AppShellScaffold extends StatelessWidget {
  const AppShellScaffold({
    super.key,
    required this.currentLocation,
    required this.child,
  });

  final String currentLocation;
  final Widget child;

  int _selectedIndex(String location) {
    if (location.startsWith('/instructors') ||
        location.startsWith('/cohorts') ||
        location.startsWith('/departments') ||
        location.startsWith('/slots') ||
        location.startsWith('/campus')) {
      return 1;
    }
    if (location.startsWith('/bookings') || location.startsWith('/book')) {
      return 2;
    }
    if (location.startsWith('/requests') ||
        location.startsWith('/reminders') ||
        location.startsWith('/notifications')) {
      return 3;
    }
    if (location.startsWith('/profile') ||
        location.startsWith('/settings') ||
        location.startsWith('/analytics') ||
        location.startsWith('/ai')) {
      return 4;
    }
    return 0;
  }

  void _onDestinationSelected(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.goNamed(AppRoutes.home);
      case 1:
        context.goNamed(AppRoutes.instructors);
      case 2:
        context.goNamed(AppRoutes.bookings);
      case 3:
        context.goNamed(AppRoutes.requests);
      case 4:
        context.goNamed(AppRoutes.profile);
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeIndex = _selectedIndex(currentLocation);

    return LayoutBuilder(
      builder: (context, constraints) {
        final isTablet = constraints.maxWidth >= 720;

        if (isTablet) {
          return Scaffold(
            body: Row(
              children: [
                NavigationRail(
                  selectedIndex: activeIndex,
                  onDestinationSelected: (idx) => _onDestinationSelected(context, idx),
                  labelType: NavigationRailLabelType.all,
                  destinations: const [
                    NavigationRailDestination(
                      icon: Icon(Icons.home_outlined),
                      selectedIcon: Icon(Icons.home),
                      label: Text('Home'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.school_outlined),
                      selectedIcon: Icon(Icons.school),
                      label: Text('Instructors'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.calendar_today_outlined),
                      selectedIcon: Icon(Icons.calendar_today),
                      label: Text('Bookings'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.forward_to_inbox_outlined),
                      selectedIcon: Icon(Icons.forward_to_inbox),
                      label: Text('Requests'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.person_outline),
                      selectedIcon: Icon(Icons.person),
                      label: Text('Profile'),
                    ),
                  ],
                ),
                const VerticalDivider(width: 1),
                Expanded(
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 960),
                      child: child,
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        return Scaffold(
          body: child,
          bottomNavigationBar: NavigationBar(
            selectedIndex: activeIndex,
            onDestinationSelected: (idx) => _onDestinationSelected(context, idx),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Icon(Icons.school_outlined),
                selectedIcon: Icon(Icons.school),
                label: 'Instructors',
              ),
              NavigationDestination(
                icon: Icon(Icons.calendar_today_outlined),
                selectedIcon: Icon(Icons.calendar_today),
                label: 'Bookings',
              ),
              NavigationDestination(
                icon: Icon(Icons.forward_to_inbox_outlined),
                selectedIcon: Icon(Icons.forward_to_inbox),
                label: 'Requests',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person),
                label: 'Profile',
              ),
            ],
          ),
        );
      },
    );
  }
}
