import 'dart:convert';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import 'package:sqlite3/sqlite3.dart';

/// Builds the Shelf REST API router backed by SQLite.
Router buildApiRouter(Database db) {
  final router = Router();

  router.get('/health', (Request req) {
    return _jsonResponse({'status': 'ok', 'service': 'team-kiwi-office-hours'});
  });

  router.get('/api/cohorts', (Request req) {
    final rows = db.select('SELECT * FROM cohorts ORDER BY code;');
    return _jsonResponse(rows.map(_rowToMap).toList());
  });

  router.get('/api/rooms', (Request req) {
    final rows = db.select('SELECT * FROM campus_rooms ORDER BY building, floor, room_number;');
    return _jsonResponse(rows.map(_rowToMap).toList());
  });

  router.get('/api/rooms/<roomNumber>', (Request req, String roomNumber) {
    final decoded = Uri.decodeComponent(roomNumber);
    final rows = db.select('SELECT * FROM campus_rooms WHERE room_number = ?;', [decoded]);
    if (rows.isEmpty) {
      return _jsonResponse({'error': 'Room not found'}, statusCode: 404);
    }
    return _jsonResponse(_rowToMap(rows.first));
  });

  router.get('/api/instructors', (Request req) {
    final cohort = req.url.queryParameters['cohort'];
    final search = req.url.queryParameters['search']?.trim().toLowerCase();
    final department = req.url.queryParameters['department'];

    final rows = db.select('SELECT * FROM instructors ORDER BY name;');
    final list = rows.map((row) {
      final map = _rowToMap(row);
      map['cohorts'] = jsonDecode(map['cohorts_json'] as String);
      return map;
    }).where((inst) {
      if (cohort != null && cohort.isNotEmpty && cohort != 'All') {
        final cohorts = (inst['cohorts'] as List).cast<String>();
        if (!cohorts.contains(cohort)) return false;
      }
      if (department != null && department.isNotEmpty && department != 'All') {
        if (inst['department'] != department) return false;
      }
      if (search != null && search.isNotEmpty) {
        final name = (inst['name'] as String).toLowerCase();
        final subject = (inst['subject'] as String).toLowerCase();
        final room = (inst['room'] as String).toLowerCase();
        if (!name.contains(search) && !subject.contains(search) && !room.contains(search)) {
          return false;
        }
      }
      return true;
    }).toList();

    return _jsonResponse(list);
  });

  router.get('/api/instructors/<id>', (Request req, String id) {
    final rows = db.select('SELECT * FROM instructors WHERE id = ?;', [id]);
    if (rows.isEmpty) {
      return _jsonResponse({'error': 'Instructor not found'}, statusCode: 404);
    }
    final map = _rowToMap(rows.first);
    map['cohorts'] = jsonDecode(map['cohorts_json'] as String);
    return _jsonResponse(map);
  });

  router.get('/api/instructors/<id>/slots', (Request req, String id) {
    final date = req.url.queryParameters['date'];
    final rows = date != null && date.isNotEmpty
        ? db.select(
            'SELECT * FROM slots WHERE instructor_id = ? AND date = ? ORDER BY start_time;',
            [id, date],
          )
        : db.select(
            'SELECT * FROM slots WHERE instructor_id = ? ORDER BY date, start_time;',
            [id],
          );
    return _jsonResponse(rows.map(_rowToMap).toList());
  });

  router.post('/api/instructors/<id>/slots', (Request req, String id) async {
    final body = jsonDecode(await req.readAsString()) as Map<String, dynamic>;
    final date = body['date'] as String;
    final startTime = body['start_time'] as String;
    final blocks = (body['blocks'] as num?)?.toInt() ?? 6;
    final parts = startTime.split(':');
    final baseMins = (int.parse(parts[0]) * 60) + int.parse(parts[1]);
    final created = <Map<String, dynamic>>[];

    for (var i = 0; i < blocks; i++) {
      final sm = baseMins + i * 5;
      final em = sm + 5;
      final s = '${(sm ~/ 60).toString().padLeft(2, '0')}:${(sm % 60).toString().padLeft(2, '0')}';
      final e = '${(em ~/ 60).toString().padLeft(2, '0')}:${(em % 60).toString().padLeft(2, '0')}';
      final existing = db.select(
        'SELECT * FROM slots WHERE instructor_id = ? AND date = ? AND start_time = ?;',
        [id, date, s],
      );
      if (existing.isNotEmpty) {
        created.add(_rowToMap(existing.first));
        continue;
      }
      final slotId = 'slot_prof_${id}_${date.replaceAll('-', '')}_${s.replaceAll(':', '')}';
      db.execute(
        'INSERT INTO slots (id, instructor_id, date, start_time, end_time, duration_minutes, is_booked, booking_id) VALUES (?, ?, ?, ?, ?, 5, 0, NULL);',
        [slotId, id, date, s, e],
      );
      created.add(_rowToMap(db.select('SELECT * FROM slots WHERE id = ?;', [slotId]).first));
    }
    return _jsonResponse(created, statusCode: 201);
  });

  router.patch('/api/instructors/<id>/presence', (Request req, String id) async {
    final body = jsonDecode(await req.readAsString()) as Map<String, dynamic>;
    final status = body['presence_status'] as String? ?? 'available';
    db.execute('UPDATE instructors SET presence_status = ? WHERE id = ?;', [status, id]);
    final rows = db.select('SELECT * FROM instructors WHERE id = ?;', [id]);
    if (rows.isEmpty) return _jsonResponse({'error': 'Instructor not found'}, statusCode: 404);
    final map = _rowToMap(rows.first);
    map['cohorts'] = jsonDecode(map['cohorts_json'] as String);
    return _jsonResponse(map);
  });

  router.patch('/api/slots/<slotId>', (Request req, String slotId) async {
    final body = jsonDecode(await req.readAsString()) as Map<String, dynamic>;
    final isBooked = (body['is_booked'] as bool? ?? false) ? 1 : 0;
    db.execute(
      'UPDATE slots SET is_booked = ?, booking_id = ? WHERE id = ?;',
      [isBooked, isBooked == 1 ? 'prof_blocked' : null, slotId],
    );
    final rows = db.select('SELECT * FROM slots WHERE id = ?;', [slotId]);
    if (rows.isEmpty) return _jsonResponse({'error': 'Slot not found'}, statusCode: 404);
    return _jsonResponse(_rowToMap(rows.first));
  });

  router.get('/api/slots/today', (Request req) {
    final date = req.url.queryParameters['date'];
    final rows = date != null && date.isNotEmpty
        ? db.select(
            'SELECT * FROM slots WHERE date = ? AND is_booked = 0 ORDER BY start_time;',
            [date],
          )
        : db.select('SELECT * FROM slots WHERE is_booked = 0 ORDER BY date, start_time LIMIT 60;');
    return _jsonResponse(rows.map(_rowToMap).toList());
  });

  router.get('/api/bookings', (Request req) {
    final rows = db.select('SELECT * FROM bookings ORDER BY created_at DESC;');
    final list = rows.map((row) {
      final map = _rowToMap(row);
      map['slot_ids'] = jsonDecode(map['slot_ids_json'] as String);
      return map;
    }).toList();
    return _jsonResponse(list);
  });

  router.post('/api/bookings', (Request req) async {
    final body = jsonDecode(await req.readAsString()) as Map<String, dynamic>;
    final id = body['id'] as String? ?? 'bk_${DateTime.now().millisecondsSinceEpoch}';
    final instructorId = body['instructor_id'] as String;
    final instructorName = body['instructor_name'] as String;
    final room = body['room'] as String;
    final slotIds = (body['slot_ids'] as List).cast<String>();
    final date = body['date'] as String;
    final startTime = body['start_time'] as String;
    final endTime = body['end_time'] as String;
    final durationMinutes = body['duration_minutes'] as int;
    final topicCategory = body['topic_category'] as String? ?? 'General';
    final reason = body['reason'] as String;
    final prepNotes = body['prep_notes'] as String? ?? '';
    final createdAt = body['created_at'] as String? ?? DateTime.now().toIso8601String();

    for (final slotId in slotIds) {
      final existing = db.select('SELECT is_booked FROM slots WHERE id = ?;', [slotId]);
      if (existing.isEmpty) {
        return _jsonResponse({'error': 'Slot $slotId not found'}, statusCode: 404);
      }
      if ((existing.first['is_booked'] as int) == 1) {
        return _jsonResponse({'error': 'Slot $slotId is already booked'}, statusCode: 409);
      }
    }

    db.execute('BEGIN TRANSACTION;');
    try {
      db.execute('''
        INSERT INTO bookings (
          id, instructor_id, instructor_name, room, slot_ids_json, date, start_time, end_time,
          duration_minutes, topic_category, reason, prep_notes, status, created_at
        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 'confirmed', ?)
      ''', [
        id,
        instructorId,
        instructorName,
        room,
        jsonEncode(slotIds),
        date,
        startTime,
        endTime,
        durationMinutes,
        topicCategory,
        reason,
        prepNotes,
        createdAt,
      ]);

      final updateSlot = db.prepare('UPDATE slots SET is_booked = 1, booking_id = ? WHERE id = ?;');
      for (final slotId in slotIds) {
        updateSlot.execute([id, slotId]);
      }
      updateSlot.dispose();
      db.execute('COMMIT;');
    } catch (e) {
      db.execute('ROLLBACK;');
      return _jsonResponse({'error': e.toString()}, statusCode: 500);
    }

    return _jsonResponse({
      'id': id,
      'instructor_id': instructorId,
      'instructor_name': instructorName,
      'room': room,
      'slot_ids': slotIds,
      'date': date,
      'start_time': startTime,
      'end_time': endTime,
      'duration_minutes': durationMinutes,
      'topic_category': topicCategory,
      'reason': reason,
      'prep_notes': prepNotes,
      'status': 'confirmed',
      'created_at': createdAt,
    }, statusCode: 201);
  });

  router.patch('/api/bookings/<id>/reschedule', (Request req, String id) async {
    final existing = db.select('SELECT * FROM bookings WHERE id = ?;', [id]);
    if (existing.isEmpty) {
      return _jsonResponse({'error': 'Booking not found'}, statusCode: 404);
    }
    final body = jsonDecode(await req.readAsString()) as Map<String, dynamic>;
    final rawSlots = (body['slots'] as List).cast<Map<String, dynamic>>();
    if (rawSlots.isEmpty) {
      return _jsonResponse({'error': 'New slots required'}, statusCode: 400);
    }
    final slotIds = rawSlots.map((s) => s['id'] as String).toList();
    final newDate = rawSlots.first['date'] as String;
    final startTime = rawSlots.first['start_time'] as String;
    final endTime = rawSlots.last['end_time'] as String;
    final durationMinutes = rawSlots.fold<int>(
      0,
      (sum, s) => sum + ((s['duration_minutes'] as num?)?.toInt() ?? 5),
    );

    db.execute('UPDATE slots SET is_booked = 0, booking_id = NULL WHERE booking_id = ?;', [id]);
    for (final slotId in slotIds) {
      db.execute('UPDATE slots SET is_booked = 1, booking_id = ? WHERE id = ?;', [id, slotId]);
    }
    db.execute(
      'UPDATE bookings SET slot_ids_json = ?, date = ?, start_time = ?, end_time = ?, duration_minutes = ?, status = ? WHERE id = ?;',
      [jsonEncode(slotIds), newDate, startTime, endTime, durationMinutes, 'confirmed', id],
    );
    final updated = _rowToMap(db.select('SELECT * FROM bookings WHERE id = ?;', [id]).first);
    updated['slot_ids'] = jsonDecode(updated['slot_ids_json'] as String);
    return _jsonResponse(updated);
  });

  router.patch('/api/bookings/<id>', (Request req, String id) async {
    final body = jsonDecode(await req.readAsString()) as Map<String, dynamic>;
    final existing = db.select('SELECT * FROM bookings WHERE id = ?;', [id]);
    if (existing.isEmpty) {
      return _jsonResponse({'error': 'Booking not found'}, statusCode: 404);
    }
    final current = _rowToMap(existing.first);
    final newStatus = body['status'] as String? ?? current['status'] as String;
    final newNotes = body['prep_notes'] as String? ?? current['prep_notes'] as String;

    db.execute('UPDATE bookings SET status = ?, prep_notes = ? WHERE id = ?;', [
      newStatus,
      newNotes,
      id,
    ]);

    if (newStatus == 'cancelled') {
      db.execute('UPDATE slots SET is_booked = 0, booking_id = NULL WHERE booking_id = ?;', [id]);
    }

    final updated = _rowToMap(db.select('SELECT * FROM bookings WHERE id = ?;', [id]).first);
    updated['slot_ids'] = jsonDecode(updated['slot_ids_json'] as String);
    return _jsonResponse(updated);
  });

  router.get('/api/requests', (Request req) {
    final rows = db.select('SELECT * FROM instructor_requests ORDER BY created_at DESC;');
    return _jsonResponse(rows.map(_rowToMap).toList());
  });

  router.post('/api/requests', (Request req) async {
    final body = jsonDecode(await req.readAsString()) as Map<String, dynamic>;
    final id = body['id'] as String? ?? 'req_${DateTime.now().millisecondsSinceEpoch}';
    final createdAt = body['created_at'] as String? ?? DateTime.now().toIso8601String();
    db.execute('''
      INSERT INTO instructor_requests (
        id, instructor_id, instructor_name, preferred_date, preferred_time,
        duration_minutes, reason, status, instructor_reply, created_at
      ) VALUES (?, ?, ?, ?, ?, ?, ?, 'pending', '', ?)
    ''', [
      id,
      body['instructor_id'],
      body['instructor_name'],
      body['preferred_date'],
      body['preferred_time'],
      body['duration_minutes'] ?? 5,
      body['reason'],
      createdAt,
    ]);
    final created = _rowToMap(db.select('SELECT * FROM instructor_requests WHERE id = ?;', [id]).first);
    return _jsonResponse(created, statusCode: 201);
  });

  router.patch('/api/requests/<id>', (Request req, String id) async {
    final body = jsonDecode(await req.readAsString()) as Map<String, dynamic>;
    final existing = db.select('SELECT * FROM instructor_requests WHERE id = ?;', [id]);
    if (existing.isEmpty) {
      return _jsonResponse({'error': 'Request not found'}, statusCode: 404);
    }
    final status = body['status'] as String? ?? existing.first['status'] as String;
    final reply = body['instructor_reply'] as String? ?? existing.first['instructor_reply'] as String;
    db.execute(
      'UPDATE instructor_requests SET status = ?, instructor_reply = ? WHERE id = ?;',
      [status, reply, id],
    );
    final updated = _rowToMap(db.select('SELECT * FROM instructor_requests WHERE id = ?;', [id]).first);
    return _jsonResponse(updated);
  });

  router.get('/api/reviews', (Request req) {
    final rows = db.select('SELECT * FROM reviews ORDER BY created_at DESC;');
    return _jsonResponse(rows.map(_rowToMap).toList());
  });

  router.post('/api/reviews', (Request req) async {
    final body = jsonDecode(await req.readAsString()) as Map<String, dynamic>;
    final id = body['id'] as String? ?? 'rev_${DateTime.now().millisecondsSinceEpoch}';
    final createdAt = body['created_at'] as String? ?? DateTime.now().toIso8601String();
    db.execute('''
      INSERT INTO reviews (id, instructor_id, booking_id, rating, comment, helpful_tag, created_at)
      VALUES (?, ?, ?, ?, ?, ?, ?)
    ''', [
      id,
      body['instructor_id'],
      body['booking_id'],
      body['rating'],
      body['comment'],
      body['helpful_tag'] ?? 'Helpful',
      createdAt,
    ]);
    final created = _rowToMap(db.select('SELECT * FROM reviews WHERE id = ?;', [id]).first);
    return _jsonResponse(created, statusCode: 201);
  });

  return router;
}

Map<String, dynamic> _rowToMap(Row row) {
  final map = <String, dynamic>{};
  for (final key in row.keys) {
    map[key] = row[key];
  }
  return map;
}

Response _jsonResponse(Object data, {int statusCode = 200}) {
  return Response(
    statusCode,
    body: jsonEncode(data),
    headers: {
      'content-type': 'application/json; charset=utf-8',
      'access-control-allow-origin': '*',
      'access-control-allow-methods': 'GET, POST, PATCH, DELETE, OPTIONS',
      'access-control-allow-headers': 'Origin, Content-Type',
    },
  );
}
