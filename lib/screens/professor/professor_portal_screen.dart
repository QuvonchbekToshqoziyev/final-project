import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_constants.dart';
import '../../core/app_theme.dart';
import '../../core/date_time_utils.dart';
import '../../models/booking.dart';
import '../../models/instructor_request.dart';
import '../../state/bookings_provider.dart';
import '../../state/instructors_provider.dart';
import '../../state/professor_provider.dart';
import '../../state/requests_provider.dart';
import '../../state/slots_provider.dart';
import '../../widgets/async_state_view.dart';
import '../../widgets/kiwi_app_bar.dart';
import '../../widgets/status_badge.dart';

/// Screen 39: Professor Portal for managing presence, hours, in-app bookings, and requests.
class ProfessorPortalScreen extends ConsumerStatefulWidget {
  const ProfessorPortalScreen({super.key});

  @override
  ConsumerState<ProfessorPortalScreen> createState() => _ProfessorPortalScreenState();
}

class _ProfessorPortalScreenState extends ConsumerState<ProfessorPortalScreen> {
  String _bookingFilter = 'Active';

  @override
  Widget build(BuildContext context) {
    final profId = ref.watch(selectedProfessorIdProvider);
    final instructorsAsync = ref.watch(allInstructorsProvider);
    final bookingsAsync = ref.watch(bookingsProvider);
    final requestsAsync = ref.watch(requestsProvider);
    final slots = ref.watch(instructorSlotsProvider(profId)).value ?? const [];
    final busy = ref.watch(professorActionsProvider);

    return Scaffold(
      appBar: KiwiAppBar(title: 'Professor Portal'),
      body: AsyncStateView(
        value: instructorsAsync,
        onRetry: () => ref.invalidate(allInstructorsProvider),
        builder: (instructors) {
          final currentProf = instructors.where((i) => i.id == profId).firstOrNull ?? instructors.first;
          final freeCount = slots.where((s) => !s.isBooked).length;
          final allBookings = (bookingsAsync.value ?? const <Booking>[])
              .where((b) => b.instructorId == currentProf.id)
              .toList();
          final filteredBookings = allBookings.where((b) {
            final isExternal = b.topicCategory.startsWith('External');
            return switch (_bookingFilter) {
              'Active' => b.status == BookingStatus.confirmed || b.status == BookingStatus.checkedIn,
              'External' => isExternal,
              _ => true,
            };
          }).toList();
          final profRequests = (requestsAsync.value ?? const <InstructorRequest>[])
              .where((r) => r.instructorId == currentProf.id)
              .toList();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                color: const Color(0xFFEEF3FF),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      DropdownButtonFormField<String>(
                        initialValue: currentProf.id,
                        isExpanded: true,
                        decoration: const InputDecoration(labelText: 'Signed In Professor'),
                        items: instructors
                            .map((i) => DropdownMenuItem(
                                  value: i.id,
                                  child: Text('${i.name} · ${i.room}', overflow: TextOverflow.ellipsis),
                                ))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) ref.read(selectedProfessorIdProvider.notifier).select(v);
                        },
                      ),
                      const SizedBox(height: 12),
                      Text('Live Presence · $freeCount open 5-min slots',
                          style: Theme.of(context).textTheme.bodySmall),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: const [
                          ('available', 'Available'),
                          ('in_meeting', 'In Meeting'),
                          ('away', 'Away'),
                        ].map((entry) {
                          final (code, label) = entry;
                          return ChoiceChip(
                            label: Text(label),
                            selected: currentProf.presenceStatus == code,
                            onSelected: busy
                                ? null
                                : (_) => ref.read(professorActionsProvider.notifier).setPresenceStatus(
                                      instructorId: currentProf.id,
                                      presenceStatus: code,
                                    ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => context.pushNamed(AppRoutes.professorHours),
                      icon: const Icon(Icons.schedule),
                      label: const Text('Manage Hours'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.tonalIcon(
                      onPressed: () => context.pushNamed(AppRoutes.professorExternalBooking),
                      icon: const Icon(Icons.person_add_alt_1),
                      label: const Text('Add Outside Appt'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text('Appointments (${allBookings.length})',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: ['Active', 'External', 'All'].map((tab) {
                  return ChoiceChip(
                    label: Text(tab),
                    selected: _bookingFilter == tab,
                    onSelected: (_) => setState(() => _bookingFilter = tab),
                  );
                }).toList(),
              ),
              const SizedBox(height: 10),
              if (filteredBookings.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('No appointments in this filter.'),
                  ),
                )
              else
                ...filteredBookings.map((b) {
                  final isExternal = b.topicCategory.startsWith('External');
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${DateTimeUtils.friendlyDate(b.date)} · ${b.timeRange} (${b.durationMinutes}m)',
                                  style: const TextStyle(fontWeight: FontWeight.w700),
                                ),
                              ),
                              StatusBadge.fromStatus(b.status.value),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            isExternal ? b.topicCategory : 'In-App · ${b.topicCategory}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: isExternal ? AppTheme.amberWarning : AppTheme.skyAccent,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(b.reason),
                          if (b.status == BookingStatus.confirmed || b.status == BookingStatus.checkedIn) ...[
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                if (b.status == BookingStatus.confirmed)
                                  OutlinedButton(
                                    onPressed: busy
                                        ? null
                                        : () => ref
                                            .read(professorActionsProvider.notifier)
                                            .updateAppointmentStatus(b.id, BookingStatus.checkedIn),
                                    child: const Text('Start / Check In'),
                                  ),
                                FilledButton.tonal(
                                  onPressed: busy
                                      ? null
                                      : () => ref
                                          .read(professorActionsProvider.notifier)
                                          .updateAppointmentStatus(b.id, BookingStatus.completed),
                                  child: const Text('Complete'),
                                ),
                                TextButton(
                                  onPressed: busy
                                      ? null
                                      : () => ref
                                          .read(professorActionsProvider.notifier)
                                          .updateAppointmentStatus(b.id, BookingStatus.cancelled),
                                  child: const Text('Cancel'),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                }),
              const SizedBox(height: 14),
              Text('Custom Time Requests (${profRequests.length})',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              if (profRequests.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('No custom student requests yet.'),
                  ),
                )
              else
                ...profRequests.map((req) => Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    '${DateTimeUtils.friendlyDate(req.preferredDate)} · ${req.preferredTime} (${req.durationMinutes}m)',
                                    style: const TextStyle(fontWeight: FontWeight.w700),
                                  ),
                                ),
                                StatusBadge.fromStatus(req.status.value),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(req.reason),
                            if (req.status == RequestStatus.pending) ...[
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  FilledButton.tonal(
                                    onPressed: busy
                                        ? null
                                        : () => ref.read(professorActionsProvider.notifier).replyToRequest(
                                              requestId: req.id,
                                              status: RequestStatus.accepted,
                                              reply: 'Confirmed for ${req.preferredTime} in ${currentProf.room}.',
                                            ),
                                    child: const Text('Approve'),
                                  ),
                                  OutlinedButton(
                                    onPressed: busy
                                        ? null
                                        : () => ref.read(professorActionsProvider.notifier).replyToRequest(
                                              requestId: req.id,
                                              status: RequestStatus.declined,
                                              reply: 'Unavailable then — please pick another open slot.',
                                            ),
                                    child: const Text('Decline'),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    )),
            ],
          );
        },
      ),
    );
  }
}
