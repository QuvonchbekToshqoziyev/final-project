import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_constants.dart';
import '../../core/app_theme.dart';
import '../../models/booking.dart';
import '../../state/bookings_provider.dart';
import '../../widgets/kiwi_app_bar.dart';
import '../../widgets/status_badge.dart';

/// Screen 24: Live arrival check-in and countdown timer for 5–20 minute meetings.
class BookingCheckInScreen extends ConsumerStatefulWidget {
  const BookingCheckInScreen({super.key, required this.bookingId});

  final String bookingId;

  @override
  ConsumerState<BookingCheckInScreen> createState() => _BookingCheckInScreenState();
}

class _BookingCheckInScreenState extends ConsumerState<BookingCheckInScreen> {
  Timer? _timer;
  int _remainingSeconds = 300;
  int _totalSeconds = 300;
  bool _timerRunning = false;
  bool _initialized = false;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer(int durationMinutes) {
    if (!_initialized) {
      _totalSeconds = durationMinutes * 60;
      _remainingSeconds = _totalSeconds;
      _initialized = true;
    }
    _timer?.cancel();
    setState(() => _timerRunning = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_remainingSeconds <= 1) {
        t.cancel();
        setState(() {
          _remainingSeconds = 0;
          _timerRunning = false;
        });
      } else {
        setState(() => _remainingSeconds--);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final bookings = ref.watch(bookingsProvider).value ?? const [];
    final booking = bookings.where((b) => b.id == widget.bookingId).firstOrNull;
    if (booking == null) {
      return Scaffold(
        appBar: KiwiAppBar(title: 'Check-In'),
        body: const Center(child: Text('Booking not found.')),
      );
    }

    if (!_initialized) {
      _totalSeconds = booking.durationMinutes * 60;
      _remainingSeconds = _totalSeconds;
      _initialized = true;
    }

    final mins = (_remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final secs = (_remainingSeconds % 60).toString().padLeft(2, '0');
    final progress = _totalSeconds > 0 ? (_remainingSeconds / _totalSeconds).clamp(0.0, 1.0) : 0.0;

    return Scaffold(
      appBar: KiwiAppBar(title: 'Office-Hour Check-In'),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              StatusBadge.fromStatus(booking.status.value),
              const SizedBox(height: 10),
              Text(
                booking.instructorName,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              Text('${booking.room} · ${booking.timeRange} (${booking.durationMinutes} min)'),
              const SizedBox(height: 28),
              SizedBox(
                width: 196,
                height: 196,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox.expand(
                      child: CircularProgressIndicator(
                        value: progress,
                        strokeWidth: 10,
                        backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                        color: _remainingSeconds <= 60 ? AppTheme.amberWarning : AppTheme.skyAccent,
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '$mins:$secs',
                          style: const TextStyle(fontSize: 38, fontWeight: FontWeight.w800),
                        ),
                        Text(
                          _timerRunning ? 'In session' : 'Ready to start',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.tonalIcon(
                      onPressed: _timerRunning
                          ? () {
                              _timer?.cancel();
                              setState(() => _timerRunning = false);
                            }
                          : () async {
                              await ref
                                  .read(bookingsProvider.notifier)
                                  .updateStatus(booking.id, BookingStatus.checkedIn);
                              _startTimer(booking.durationMinutes);
                            },
                      icon: Icon(_timerRunning ? Icons.pause : Icons.play_arrow),
                      label: Text(_timerRunning ? 'Pause Timer' : 'I’m Here · Start'),
                    ),
                  ),
                  if (!_timerRunning) ...[
                    const SizedBox(width: 8),
                    IconButton.outlined(
                      tooltip: 'Reset timer',
                      onPressed: () => setState(() => _remainingSeconds = _totalSeconds),
                      icon: const Icon(Icons.replay),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () async {
                    _timer?.cancel();
                    await ref
                        .read(bookingsProvider.notifier)
                        .updateStatus(booking.id, BookingStatus.completed);
                    if (!context.mounted) return;
                    context.pushReplacementNamed(
                      AppRoutes.sessionReview,
                      pathParameters: {'bookingId': booking.id},
                    );
                  },
                  icon: const Icon(Icons.check_circle),
                  label: const Text('Complete & Rate Session'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
