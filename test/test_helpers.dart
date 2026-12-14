import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:office_hours_app/data/local_database.dart';
import 'package:office_hours_app/models/booking.dart';

/// Pumps frames while allowing background SQLite isolate calls to complete.
Future<void> pumpRealAsync(WidgetTester tester, {int cycles = 4}) async {
  for (var i = 0; i < cycles; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

/// Creates an in-memory `MockClient` backed by `LocalDatabase` so widget tests
/// exercise full HTTP JSON serialization inside Flutter's `FakeAsync` without TCP sockets.
http.Client createMockApiClient(LocalDatabase db) {
  return MockClient((request) async {
    final path = request.url.path;
    final method = request.method.toUpperCase();

    http.Response jsonRes(Object data, [int status = 200]) {
      return http.Response.bytes(
        utf8.encode(jsonEncode(data)),
        status,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    }

    if (method == 'GET' && path == '/api/cohorts') {
      final list = await db.getCohorts();
      return jsonRes(list.map((e) => e.toJson()).toList());
    }
    if (method == 'GET' && path == '/api/rooms') {
      final list = await db.getRooms();
      return jsonRes(list.map((e) => e.toJson()).toList());
    }
    if (method == 'GET' && path.startsWith('/api/rooms/')) {
      final num = Uri.decodeComponent(path.substring('/api/rooms/'.length));
      final room = await db.getRoom(num);
      return room == null ? jsonRes({'error': 'not found'}, 404) : jsonRes(room.toJson());
    }
    if (method == 'GET' && path == '/api/instructors') {
      final qp = request.url.queryParameters;
      final list = await db.getInstructors(
        cohort: qp['cohort'],
        search: qp['search'],
        department: qp['department'],
      );
      return jsonRes(list.map((e) => e.toJson()).toList());
    }
    if (method == 'GET' && path.startsWith('/api/instructors/') && path.endsWith('/slots')) {
      final id = path.split('/')[3];
      final slots = await db.getInstructorSlots(id, date: request.url.queryParameters['date']);
      return jsonRes(slots.map((e) => e.toJson()).toList());
    }
    if (method == 'GET' && path.startsWith('/api/instructors/')) {
      final id = path.substring('/api/instructors/'.length);
      final inst = await db.getInstructor(id);
      return inst == null ? jsonRes({'error': 'not found'}, 404) : jsonRes(inst.toJson());
    }
    if (method == 'GET' && path == '/api/slots/today') {
      final slots = await db.getTodayFreeSlots(date: request.url.queryParameters['date']);
      return jsonRes(slots.map((e) => e.toJson()).toList());
    }
    if (method == 'GET' && path == '/api/bookings') {
      final list = await db.getBookings();
      return jsonRes(list.map((e) => e.toJson()).toList());
    }
    if (method == 'POST' && path == '/api/bookings') {
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      final saved = await db.createBooking(Booking.fromJson(body));
      return jsonRes(saved.toJson(), 201);
    }
    if (method == 'GET' && path == '/api/requests') {
      final list = await db.getRequests();
      return jsonRes(list.map((e) => e.toJson()).toList());
    }
    if (method == 'GET' && path == '/api/reviews') {
      final list = await db.getReviews();
      return jsonRes(list.map((e) => e.toJson()).toList());
    }
    return jsonRes({'error': 'not found'}, 404);
  });
}
