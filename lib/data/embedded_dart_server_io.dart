import 'dart:convert';
import 'dart:io';

import '../models/booking.dart';
import '../models/instructor_request.dart';
import '../models/office_slot.dart';
import '../models/session_review.dart';
import 'local_database.dart';

/// Embedded pure-Dart HTTP REST server backed by the local SQLite database.
/// Guarantees real REST calls work out-of-the-box on mobile/desktop without
/// needing a separate backend terminal running, while mirroring `backend/` routes.
class EmbeddedDartServer {
  EmbeddedDartServer(this._db);

  final LocalDatabase _db;
  HttpServer? _server;

  String get baseUrl {
    final s = _server;
    if (s == null) return 'http://127.0.0.1:8080';
    return 'http://127.0.0.1:${s.port}';
  }

  bool get isRunning => _server != null;

  Future<void> start() async {
    if (_server != null) return;
    _server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    _server!.listen(_handleRequest);
  }

  Future<void> stop() async {
    await _server?.close(force: true);
    _server = null;
  }

  Future<void> _handleRequest(HttpRequest req) async {
    try {
      final path = req.uri.path;
      final method = req.method.toUpperCase();

      if (method == 'GET' && path == '/health') {
        await _writeJson(req.response, {'status': 'ok', 'mode': 'embedded_dart'});
        return;
      }

      if (method == 'GET' && path == '/api/cohorts') {
        final rows = await _db.getCohorts();
        await _writeJson(req.response, rows.map((e) => e.toJson()).toList());
        return;
      }

      if (method == 'GET' && path == '/api/rooms') {
        final rows = await _db.getRooms();
        await _writeJson(req.response, rows.map((e) => e.toJson()).toList());
        return;
      }

      if (method == 'GET' && path.startsWith('/api/rooms/')) {
        final roomNum = Uri.decodeComponent(path.substring('/api/rooms/'.length));
        final room = await _db.getRoom(roomNum);
        if (room == null) {
          await _writeJson(req.response, {'error': 'Not found'}, status: 404);
          return;
        }
        await _writeJson(req.response, room.toJson());
        return;
      }

      if (method == 'GET' && path == '/api/instructors') {
        final qp = req.uri.queryParameters;
        final list = await _db.getInstructors(
          cohort: qp['cohort'],
          search: qp['search'],
          department: qp['department'],
        );
        await _writeJson(req.response, list.map((e) => e.toJson()).toList());
        return;
      }

      if (method == 'POST' && path.startsWith('/api/instructors/') && path.endsWith('/slots')) {
        final id = path.split('/')[3];
        final body = jsonDecode(await utf8.decoder.bind(req).join()) as Map<String, dynamic>;
        final slots = await _db.addProfessorSlots(
          instructorId: id,
          date: body['date'] as String,
          startTime: body['start_time'] as String,
          blocks: (body['blocks'] as num?)?.toInt() ?? 6,
        );
        await _writeJson(req.response, slots.map((e) => e.toJson()).toList(), status: 201);
        return;
      }

      if (method == 'PATCH' && path.startsWith('/api/instructors/') && path.endsWith('/presence')) {
        final id = path.split('/')[3];
        final body = jsonDecode(await utf8.decoder.bind(req).join()) as Map<String, dynamic>;
        final updated = await _db.updateInstructorPresence(
          id,
          body['presence_status'] as String? ?? 'available',
        );
        await _writeJson(req.response, updated.toJson());
        return;
      }

      if (method == 'PATCH' && path.startsWith('/api/slots/')) {
        final slotId = path.substring('/api/slots/'.length);
        final body = jsonDecode(await utf8.decoder.bind(req).join()) as Map<String, dynamic>;
        final updated = await _db.setSlotAvailability(
          slotId: slotId,
          isBooked: body['is_booked'] as bool? ?? false,
        );
        await _writeJson(req.response, updated.toJson());
        return;
      }

      if (method == 'GET' && path.startsWith('/api/instructors/') && path.endsWith('/slots')) {
        final id = path.split('/')[3];
        final slots = await _db.getInstructorSlots(id, date: req.uri.queryParameters['date']);
        await _writeJson(req.response, slots.map((e) => e.toJson()).toList());
        return;
      }

      if (method == 'GET' && path.startsWith('/api/instructors/')) {
        final id = path.substring('/api/instructors/'.length);
        final inst = await _db.getInstructor(id);
        if (inst == null) {
          await _writeJson(req.response, {'error': 'Not found'}, status: 404);
          return;
        }
        await _writeJson(req.response, inst.toJson());
        return;
      }

      if (method == 'GET' && path == '/api/slots/today') {
        final slots = await _db.getTodayFreeSlots(date: req.uri.queryParameters['date']);
        await _writeJson(req.response, slots.map((e) => e.toJson()).toList());
        return;
      }

      if (method == 'GET' && path == '/api/bookings') {
        final list = await _db.getBookings();
        await _writeJson(req.response, list.map((e) => e.toJson()).toList());
        return;
      }

      if (method == 'POST' && path == '/api/bookings') {
        final body = jsonDecode(await utf8.decoder.bind(req).join()) as Map<String, dynamic>;
        final booking = Booking.fromJson(body);
        final saved = await _db.createBooking(booking);
        await _writeJson(req.response, saved.toJson(), status: 201);
        return;
      }

      if (method == 'PATCH' &&
          path.startsWith('/api/bookings/') &&
          path.endsWith('/reschedule')) {
        final id = path.split('/')[3];
        final body = jsonDecode(await utf8.decoder.bind(req).join()) as Map<String, dynamic>;
        final slots = (body['slots'] as List)
            .cast<Map<String, dynamic>>()
            .map(OfficeSlot.fromJson)
            .toList();
        final updated = await _db.rescheduleBooking(bookingId: id, newSlots: slots);
        await _writeJson(req.response, updated.toJson());
        return;
      }

      if (method == 'PATCH' && path.startsWith('/api/bookings/')) {
        final id = path.substring('/api/bookings/'.length);
        final body = jsonDecode(await utf8.decoder.bind(req).join()) as Map<String, dynamic>;
        final status = BookingStatus.fromValue(body['status'] as String? ?? 'confirmed');
        final updated = await _db.updateBookingStatus(
          id,
          status,
          prepNotes: body['prep_notes'] as String?,
        );
        await _writeJson(req.response, updated.toJson());
        return;
      }

      if (method == 'GET' && path == '/api/requests') {
        final list = await _db.getRequests();
        await _writeJson(req.response, list.map((e) => e.toJson()).toList());
        return;
      }

      if (method == 'POST' && path == '/api/requests') {
        final body = jsonDecode(await utf8.decoder.bind(req).join()) as Map<String, dynamic>;
        final created = await _db.createRequest(InstructorRequest.fromJson(body));
        await _writeJson(req.response, created.toJson(), status: 201);
        return;
      }

      if (method == 'PATCH' && path.startsWith('/api/requests/')) {
        final id = path.substring('/api/requests/'.length);
        final body = jsonDecode(await utf8.decoder.bind(req).join()) as Map<String, dynamic>;
        final updated = await _db.updateRequestStatus(
          id,
          RequestStatus.fromValue(body['status'] as String? ?? 'pending'),
          reply: body['instructor_reply'] as String?,
        );
        await _writeJson(req.response, updated.toJson());
        return;
      }

      if (method == 'GET' && path == '/api/reviews') {
        final list = await _db.getReviews();
        await _writeJson(req.response, list.map((e) => e.toJson()).toList());
        return;
      }

      if (method == 'POST' && path == '/api/reviews') {
        final body = jsonDecode(await utf8.decoder.bind(req).join()) as Map<String, dynamic>;
        final created = await _db.addReview(SessionReview.fromJson(body));
        await _writeJson(req.response, created.toJson(), status: 201);
        return;
      }

      await _writeJson(req.response, {'error': 'Route not found: $path'}, status: 404);
    } catch (e) {
      await _writeJson(req.response, {'error': e.toString()}, status: 400);
    }
  }

  Future<void> _writeJson(HttpResponse response, Object payload, {int status = 200}) async {
    response.statusCode = status;
    response.headers.contentType = ContentType.json;
    response.write(jsonEncode(payload));
    await response.close();
  }
}
