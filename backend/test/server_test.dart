import 'dart:convert';
import 'package:office_hours_backend/database.dart';
import 'package:office_hours_backend/routes.dart';
import 'package:office_hours_backend/seed_data.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

void main() {
  late BackendDatabase backendDb;
  late Handler handler;

  setUp(() {
    backendDb = BackendDatabase.open(':memory:');
    seedDatabase(backendDb.db);
    handler = buildApiRouter(backendDb.db).call;
  });

  tearDown(() {
    backendDb.close();
  });

  test('GET /health returns ok status', () async {
    final res = await handler(Request('GET', Uri.parse('http://localhost/health')));
    expect(res.statusCode, 200);
    final body = jsonDecode(await res.readAsString()) as Map<String, dynamic>;
    expect(body['status'], 'ok');
  });

  test('GET /api/instructors returns seeded instructors and filters by cohort', () async {
    final res = await handler(Request('GET', Uri.parse('http://localhost/api/instructors?cohort=AI-24')));
    expect(res.statusCode, 200);
    final list = jsonDecode(await res.readAsString()) as List;
    expect(list.isNotEmpty, true);
    for (final item in list) {
      expect((item['cohorts'] as List), contains('AI-24'));
    }
  });

  test('GET /api/instructors/:id/slots returns 5-minute granular slots', () async {
    final res = await handler(Request('GET', Uri.parse('http://localhost/api/instructors/inst_karimov/slots')));
    expect(res.statusCode, 200);
    final list = jsonDecode(await res.readAsString()) as List;
    expect(list.length, 48); // 4 days * 12 five-minute slots
    expect(list.first['duration_minutes'], 5);
  });

  test('POST /api/bookings books 5-minute slot and PATCH cancels it', () async {
    final slotsRes = await handler(
      Request('GET', Uri.parse('http://localhost/api/instructors/inst_aliyeva/slots')),
    );
    final slots = (jsonDecode(await slotsRes.readAsString()) as List).cast<Map<String, dynamic>>();
    final freeSlot = slots.firstWhere((s) => s['is_booked'] == 0);

    final createRes = await handler(
      Request(
        'POST',
        Uri.parse('http://localhost/api/bookings'),
        body: jsonEncode({
          'id': 'bk_test_1',
          'instructor_id': 'inst_aliyeva',
          'instructor_name': 'Ms. D. Aliyeva',
          'room': 'Room 118',
          'slot_ids': [freeSlot['id']],
          'date': freeSlot['date'],
          'start_time': freeSlot['start_time'],
          'end_time': freeSlot['end_time'],
          'duration_minutes': 5,
          'topic_category': 'Architecture',
          'reason': 'Discuss clean architecture layers for Flutter final project.',
        }),
      ),
    );
    expect(createRes.statusCode, 201);

    final cancelRes = await handler(
      Request(
        'PATCH',
        Uri.parse('http://localhost/api/bookings/bk_test_1'),
        body: jsonEncode({'status': 'cancelled'}),
      ),
    );
    expect(cancelRes.statusCode, 200);
    final cancelled = jsonDecode(await cancelRes.readAsString()) as Map<String, dynamic>;
    expect(cancelled['status'], 'cancelled');
  });

  test('Professor endpoints publish/block slots and update presence', () async {
    final pubRes = await handler(
      Request(
        'POST',
        Uri.parse('http://localhost/api/instructors/inst_karimov/slots'),
        body: jsonEncode({'date': '2026-12-25', 'start_time': '17:00', 'blocks': 3}),
      ),
    );
    expect(pubRes.statusCode, 201);
    final created = (jsonDecode(await pubRes.readAsString()) as List).cast<Map<String, dynamic>>();
    expect(created.length, 3);

    final blockRes = await handler(
      Request(
        'PATCH',
        Uri.parse('http://localhost/api/slots/${created.first['id']}'),
        body: jsonEncode({'is_booked': true}),
      ),
    );
    expect(blockRes.statusCode, 200);
    expect((jsonDecode(await blockRes.readAsString()) as Map)['is_booked'], 1);

    final presRes = await handler(
      Request(
        'PATCH',
        Uri.parse('http://localhost/api/instructors/inst_karimov/presence'),
        body: jsonEncode({'presence_status': 'in_meeting'}),
      ),
    );
    expect(presRes.statusCode, 200);
    expect((jsonDecode(await presRes.readAsString()) as Map)['presence_status'], 'in_meeting');
  });

  test('PATCH /api/bookings/:id/reschedule moves reservation to new slots', () async {
    final slotsRes = await handler(
      Request('GET', Uri.parse('http://localhost/api/instructors/inst_rashidova/slots')),
    );
    final freeSlots = (jsonDecode(await slotsRes.readAsString()) as List)
        .cast<Map<String, dynamic>>()
        .where((s) => s['is_booked'] == 0)
        .take(2)
        .toList();

    final reschedRes = await handler(
      Request(
        'PATCH',
        Uri.parse('http://localhost/api/bookings/bk_seed_2/reschedule'),
        body: jsonEncode({'slots': freeSlots}),
      ),
    );
    expect(reschedRes.statusCode, 200);
    final updated = jsonDecode(await reschedRes.readAsString()) as Map<String, dynamic>;
    expect(updated['duration_minutes'], 10);
    expect((updated['slot_ids'] as List).length, 2);
  });
}
