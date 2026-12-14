import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_constants.dart';
import '../../models/booking.dart';
import '../../state/bookings_provider.dart';
import '../../widgets/kiwi_app_bar.dart';

/// Screen 22: Booking cancellation screen releasing reserved 5-minute slots.
class CancelBookingScreen extends ConsumerStatefulWidget {
  const CancelBookingScreen({super.key, required this.bookingId});

  final String bookingId;

  @override
  ConsumerState<CancelBookingScreen> createState() => _CancelBookingScreenState();
}

class _CancelBookingScreenState extends ConsumerState<CancelBookingScreen> {
  String _selectedReason = AppConstants.cancellationReasons.first;
  bool _submitting = false;

  Future<void> _confirmCancel() async {
    setState(() => _submitting = true);
    await ref.read(bookingsProvider.notifier).updateStatus(
          widget.bookingId,
          BookingStatus.cancelled,
          prepNotes: 'Cancelled: $_selectedReason',
        );
    if (!mounted) return;
    context.goNamed(AppRoutes.bookings);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: KiwiAppBar(title: 'Cancel Booking'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Why are you cancelling? Your 5-minute slot(s) will immediately reopen for classmates.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 12),
            ...AppConstants.cancellationReasons.map((reason) {
              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  _selectedReason == reason
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  color: Theme.of(context).colorScheme.primary,
                ),
                title: Text(reason),
                onTap: () => setState(() => _selectedReason = reason),
              );
            }),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
                onPressed: _submitting ? null : _confirmCancel,
                child: const Text('Confirm Cancellation'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
