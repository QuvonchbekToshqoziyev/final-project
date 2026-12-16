import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_constants.dart';
import '../../models/booking.dart';
import '../../state/bookings_provider.dart';
import '../../widgets/async_state_view.dart';
import '../../widgets/booking_card.dart';
import '../../widgets/kiwi_app_bar.dart';

/// Screen 20: Filterable list of all student office-hour bookings.
class MyBookingsScreen extends ConsumerStatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  ConsumerState<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends ConsumerState<MyBookingsScreen> {
  String _filter = 'All';
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final bookingsAsync = ref.watch(bookingsProvider);
    final counts = ref.watch(bookingCountsProvider);
    final tabs = [
      ('All', counts.all, Icons.apps),
      ('Upcoming', counts.upcoming, Icons.upcoming),
      ('Completed', counts.completed, Icons.check_circle_outline),
      ('Cancelled', counts.cancelled, Icons.cancel_outlined),
    ];

    return Scaffold(
      appBar: KiwiAppBar(title: 'My Bookings', isRootTab: true),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Filter by instructor, room, or reason...',
                isDense: true,
              ),
              onChanged: (value) => setState(() => _query = value.trim().toLowerCase()),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: tabs.map((entry) {
                final (tab, count, icon) = entry;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    avatar: Icon(icon, size: 16),
                    label: Text('$tab ($count)'),
                    selected: _filter == tab,
                    onSelected: (_) => setState(() => _filter = tab),
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: AsyncStateView(
              value: bookingsAsync,
              onRetry: () => ref.read(bookingsProvider.notifier).refresh(),
              emptyTitle: 'No bookings yet',
              emptySubtitle: 'Pick an instructor and reserve a 5-minute slot in seconds.',
              builder: (list) {
                final filtered = list.where((b) {
                  final matchesStatus = switch (_filter) {
                    'Upcoming' => b.status == BookingStatus.confirmed || b.status == BookingStatus.checkedIn,
                    'Completed' => b.status == BookingStatus.completed,
                    'Cancelled' => b.status == BookingStatus.cancelled,
                    _ => true,
                  };
                  if (!matchesStatus) return false;
                  if (_query.isEmpty) return true;
                  return b.instructorName.toLowerCase().contains(_query) ||
                      b.room.toLowerCase().contains(_query) ||
                      b.reason.toLowerCase().contains(_query);
                }).toList();

                if (filtered.isEmpty) {
                  return Center(child: Text('No $_filter bookings found.'));
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filtered.length,
                  itemBuilder: (context, idx) {
                    final b = filtered[idx];
                    return BookingCard(
                      booking: b,
                      onTap: () => context.pushNamed(
                        AppRoutes.bookingDetail,
                        pathParameters: {'bookingId': b.id},
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
