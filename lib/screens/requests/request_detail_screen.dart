import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_constants.dart';
import '../../core/date_time_utils.dart';
import '../../models/instructor_request.dart';
import '../../state/requests_provider.dart';
import '../../widgets/async_state_view.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/kiwi_app_bar.dart';

/// Screen 26: Request detail screen accepting [requestId] route argument.
class RequestDetailScreen extends ConsumerWidget {
  const RequestDetailScreen({super.key, required this.requestId});

  final String requestId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final requestsAsync = ref.watch(requestsProvider);

    return Scaffold(
      appBar: KiwiAppBar(title: 'Request Detail'),
      body: AsyncStateView(
        value: requestsAsync,
        onRetry: () => ref.read(requestsProvider.notifier).refresh(),
        builder: (list) {
          final req = list.where((r) => r.id == requestId).firstOrNull;
          if (req == null) {
            return const Center(child: Text('Request not found.'));
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                req.instructorName,
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                              ),
                            ),
                            StatusBadge.fromStatus(req.status.value),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text('Preferred Date: ${DateTimeUtils.friendlyDate(req.preferredDate)}'),
                        Text('Preferred Time: ${req.preferredTime} (${req.durationMinutes} min)'),
                        const Divider(height: 22),
                        const Text('Reason', style: TextStyle(fontWeight: FontWeight.w700)),
                        Text(req.reason),
                        if (req.instructorReply.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          const Text('Instructor Reply', style: TextStyle(fontWeight: FontWeight.w700)),
                          Text(req.instructorReply),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (req.status == RequestStatus.pending) ...[
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.tonal(
                      onPressed: () async {
                        await ref.read(requestsProvider.notifier).updateStatus(
                              req.id,
                              RequestStatus.accepted,
                              reply: 'Approved! Meet in office at ${req.preferredTime}.',
                            );
                      },
                      child: const Text('Simulate Instructor Accept (Demo)'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () =>
                          ref.read(requestsProvider.notifier).withdrawRequest(req.id),
                      child: const Text('Withdraw Request'),
                    ),
                  ),
                ],
                if (req.status == RequestStatus.accepted)
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () => context.pushNamed(
                        AppRoutes.instructorDetail,
                        pathParameters: {'instructorId': req.instructorId},
                      ),
                      child: const Text('Open Instructor Slots'),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
