import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/booking.dart';
import '../models/instructor_request.dart';
import '../models/office_slot.dart';
import '../models/session_review.dart';
import 'local_database.dart';

/// Web-compatible HTTP client wrapper that routes `/api/*` requests to [LocalDatabaseStore]
/// when running in embedded mode on Flutter Web, while delegating external URLs (e.g. Gemini)
/// to the real browser [http.Client].
class WebLocalHttpClient extends http.BaseClient {
  WebLocalHttpClient({
    required this.db,
    required this.useLocalStore,
    http.Client? delegate,
  }) : _delegate = delegate ?? http.Client();

  final LocalDatabaseStore db;
  final bool Function() useLocalStore;
  final http.Client _delegate;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final host = request.url.host;
    final isLocalApi = (host == '127.0.0.1' || host == 'localhost') &&
        (request.url.path == '/health' || request.url.path.startsWith('/api/'));

    if (!useLocalStore() || !isLocalApi) {
      return _delegate.send(request);
    }

    final bodyText = request is http.Request ? request.body : '';
    final path = request.url.path;
    final method = request.method.toUpperCase();

    http.StreamedResponse jsonResp(Object payload, [int status = 200]) {
      final bytes = utf8.encode(jsonEncode(payload));
      return http.StreamedResponse(
        Stream.value(bytes),
        status,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    }

    try {
      if (method == 'GET' && path == '/health') {
        return jsonResp({'status': 'ok', 'mode': 'web_local_store'});
      }
      if (method == 'GET' && path == '/api/cohorts') {
        return jsonResp((await db.getCohorts()).map((e) => e.toJson()).toList());
      }
      if (method == 'GET' && path == '/api/rooms') {
        return jsonResp((await db.getRooms()).map((e) => e.toJson()).toList());
      }
      if (method == 'GET' && path.startsWith('/api/rooms/')) {
        final roomNum = Uri.decodeComponent(path.substring('/api/rooms/'.length));
        final room = await db.getRoom(roomNum);
        return room == null ? jsonResp({'error': 'Not found'}, 404) : jsonResp(room.toJson());
      }
      if (method == 'GET' && path == '/api/instructors') {
        final qp = request.url.queryParameters;
        final list = await db.getInstructors(
          cohort: qp['cohort'],
          search: qp['search'],
          department: qp['department'],
        );
        return jsonResp(list.map((e) => e.toJson()).toList());
      }
      if (method == 'POST' && path.startsWith('/api/instructors/') && path.endsWith('/slots')) {
        final id = path.split('/')[3];
        final body = jsonDecode(bodyText) as Map<String, dynamic>;
        final created = await db.addProfessorSlots(
          instructorId: id,
          date: body['date'] as String,
          startTime: body['start_time'] as String,
          blocks: (body['blocks'] as num?)?.toInt() ?? 6,
        );
        return jsonResp(created.map((e) => e.toJson()).toList(), 201);
      }
      if (method == 'PATCH' && path.startsWith('/api/instructors/') && path.endsWith('/presence')) {
        final id = path.split('/')[3];
        final body = jsonDecode(bodyText) as Map<String, dynamic>;
        final updated = await db.updateInstructorPresence(
          id,
          body['presence_status'] as String? ?? 'available',
        );
        return jsonResp(updated.toJson());
      }
      if (method == 'PATCH' && path.startsWith('/api/slots/')) {
        final slotId = path.substring('/api/slots/'.length);
        final body = jsonDecode(bodyText) as Map<String, dynamic>;
        final updated = await db.setSlotAvailability(
          slotId: slotId,
          isBooked: body['is_booked'] as bool? ?? false,
        );
        return jsonResp(updated.toJson());
      }
      if (method == 'GET' && path.startsWith('/api/instructors/') && path.endsWith('/slots')) {
        final id = path.split('/')[3];
        final slots = await db.getInstructorSlots(id, date: request.url.queryParameters['date']);
        return jsonResp(slots.map((e) => e.toJson()).toList());
      }
      if (method == 'GET' && path.startsWith('/api/instructors/')) {
        final id = path.substring('/api/instructors/'.length);
        final inst = await db.getInstructor(id);
        return inst == null ? jsonResp({'error': 'Not found'}, 404) : jsonResp(inst.toJson());
      }
      if (method == 'GET' && path == '/api/slots/today') {
        final slots = await db.getTodayFreeSlots(date: request.url.queryParameters['date']);
        return jsonResp(slots.map((e) => e.toJson()).toList());
      }
      if (method == 'GET' && path == '/api/bookings') {
        return jsonResp((await db.getBookings()).map((e) => e.toJson()).toList());
      }
      if (method == 'POST' && path == '/api/bookings') {
        final saved = await db.createBooking(Booking.fromJson(jsonDecode(bodyText) as Map<String, dynamic>));
        return jsonResp(saved.toJson(), 201);
      }
      if (method == 'PATCH' &&
          path.startsWith('/api/bookings/') &&
          path.endsWith('/reschedule')) {
        final id = path.split('/')[3];
        final body = jsonDecode(bodyText) as Map<String, dynamic>;
        final slots = (body['slots'] as List)
            .cast<Map<String, dynamic>>()
            .map(OfficeSlot.fromJson)
            .toList();
        final updated = await db.rescheduleBooking(bookingId: id, newSlots: slots);
        return jsonResp(updated.toJson());
      }
      if (method == 'PATCH' && path.startsWith('/api/bookings/')) {
        final id = path.substring('/api/bookings/'.length);
        final body = jsonDecode(bodyText) as Map<String, dynamic>;
        final status = BookingStatus.fromValue(body['status'] as String? ?? 'confirmed');
        final updated = await db.updateBookingStatus(id, status, prepNotes: body['prep_notes'] as String?);
        return jsonResp(updated.toJson());
      }
      if (method == 'GET' && path == '/api/requests') {
        return jsonResp((await db.getRequests()).map((e) => e.toJson()).toList());
      }
      if (method == 'POST' && path == '/api/requests') {
        final created = await db.createRequest(
          InstructorRequest.fromJson(jsonDecode(bodyText) as Map<String, dynamic>),
        );
        return jsonResp(created.toJson(), 201);
      }
      if (method == 'PATCH' && path.startsWith('/api/requests/')) {
        final id = path.substring('/api/requests/'.length);
        final body = jsonDecode(bodyText) as Map<String, dynamic>;
        final updated = await db.updateRequestStatus(
          id,
          RequestStatus.fromValue(body['status'] as String? ?? 'pending'),
          reply: body['instructor_reply'] as String?,
        );
        return jsonResp(updated.toJson());
      }
      if (method == 'GET' && path == '/api/reviews') {
        return jsonResp((await db.getReviews()).map((e) => e.toJson()).toList());
      }
      if (method == 'POST' && path == '/api/reviews') {
        final created = await db.addReview(SessionReview.fromJson(jsonDecode(bodyText) as Map<String, dynamic>));
        return jsonResp(created.toJson(), 201);
      }
      return jsonResp({'error': 'Route not found: $path'}, 404);
    } catch (e) {
      return jsonResp({'error': e.toString()}, 400);
    }
  }

  @override
  void close() => _delegate.close();
}
