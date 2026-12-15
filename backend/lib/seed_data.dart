import 'dart:convert';
import 'package:sqlite3/sqlite3.dart';

/// Seeds realistic Uzbekistan university cohorts, rooms, instructors,
/// 5-minute office-hour slots, initial bookings, and requests if empty.
void seedDatabase(Database db) {
  final countResult = db.select('SELECT COUNT(*) AS cnt FROM instructors;');
  final count = countResult.first['cnt'] as int;
  if (count > 0) return;

  final cohorts = [
    ('SE-24', 'Software Engineering 2024', 'Software Engineering', 34),
    ('SE-25', 'Software Engineering 2025', 'Software Engineering', 38),
    ('CS-24', 'Computer Science 2024', 'Computer Science', 32),
    ('AI-24', 'Artificial Intelligence 2024', 'AI & Data Science', 28),
  ];

  final cohortStmt = db.prepare(
    'INSERT OR IGNORE INTO cohorts (code, title, department, student_count) VALUES (?, ?, ?, ?)',
  );
  for (final c in cohorts) {
    cohortStmt.execute([c.$1, c.$2, c.$3, c.$4]);
  }
  cohortStmt.dispose();

  final rooms = [
    ('Room 305', 'Main Academic Block', 3, 'East Wing', 'Take elevator near Central Lobby to 3rd floor, turn right past CS Lab.'),
    ('Room 214', 'Main Academic Block', 2, 'North Wing', 'Second floor opposite the Database Systems seminar room.'),
    ('Room 410', 'Innovation Wing', 4, 'West Wing', 'Fourth floor next to the Algorithms & Competitive Programming hub.'),
    ('Room 118', 'Design & Media Block', 1, 'South Wing', 'Ground floor near the student coworking atrium.'),
    ('Room 322', 'AI Research Center', 3, 'North Wing', 'Third floor past the Robotics studio.'),
    ('Room 204', 'Main Academic Block', 2, 'West Wing', 'Second floor beside the Dean office.'),
    ('Atrium Study Lounge', 'Main Academic Block', 1, 'Central Atrium', 'Ground floor main entrance, open tables beside the campus coffee bar.'),
    ('Collaboration Pod A', 'Innovation Wing', 2, 'East Wing', 'Second floor glass pod near the Robotics & Hackathon open zone.'),
    ('AI Commons Hub', 'AI Research Center', 1, 'South Wing', 'Ground floor shared student-faculty meetup tables opposite Reception.'),
  ];

  final roomStmt = db.prepare(
    'INSERT OR IGNORE INTO campus_rooms (room_number, building, floor, wing, landmarks) VALUES (?, ?, ?, ?, ?)',
  );
  for (final r in rooms) {
    roomStmt.execute([r.$1, r.$2, r.$3, r.$4, r.$5]);
  }
  roomStmt.dispose();

  final instructors = [
    (
      'inst_karimov',
      'Dr. A. Karimov',
      'Mobile Programming',
      'Software Engineering',
      'Room 305',
      'Main Academic Block',
      ['SE-24', 'SE-25'],
      'Specializes in Flutter architecture, state management, and mobile UX.',
      'Tue & Thu 14:00–15:00 (5-min slots)',
      'available',
      4.9,
      8,
    ),
    (
      'inst_rashidova',
      'Prof. N. Rashidova',
      'Databases & SQL',
      'Software Engineering',
      'Room 214',
      'Main Academic Block',
      ['SE-24', 'CS-24'],
      'Focuses on relational schema design, query optimization, and SQLite.',
      'Wed & Fri 10:00–11:00 (5-min slots)',
      'available',
      4.8,
      12,
    ),
    (
      'inst_yusupov',
      'Dr. S. Yusupov',
      'Algorithms & Data Structures',
      'Computer Science',
      'Room 410',
      'Innovation Wing',
      ['CS-24', 'SE-24', 'AI-24'],
      'Competitive programming coach and graph algorithms researcher.',
      'Mon & Thu 15:00–16:00 (5-min slots)',
      'in_meeting',
      4.9,
      10,
    ),
    (
      'inst_aliyeva',
      'Ms. D. Aliyeva',
      'Software Design',
      'Software Engineering',
      'Room 118',
      'Design & Media Block',
      ['SE-25', 'SE-24'],
      'Teaches clean architecture, UML modeling, and design patterns.',
      'Tue & Fri 11:00–12:00 (5-min slots)',
      'available',
      4.7,
      15,
    ),
    (
      'inst_tursunov',
      'Dr. B. Tursunov',
      'Applied Machine Learning',
      'AI & Data Science',
      'Room 322',
      'AI Research Center',
      ['AI-24', 'CS-24'],
      'Advises student capstone projects on LLMs, Gemini APIs, and Edge AI.',
      'Wed & Thu 16:00–17:00 (5-min slots)',
      'available',
      4.9,
      9,
    ),
    (
      'inst_kadirova',
      'Ms. M. Kadirova',
      'Computer Networks',
      'Computer Science',
      'Room 204',
      'Main Academic Block',
      ['CS-24', 'SE-25'],
      'Guides labs on REST APIs, TCP/IP, HTTP protocols, and backend security.',
      'Mon & Wed 13:00–14:00 (5-min slots)',
      'away',
      4.6,
      18,
    ),
  ];

  final instStmt = db.prepare('''
    INSERT OR IGNORE INTO instructors (
      id, name, subject, department, room, building, cohorts_json,
      bio, office_hours_summary, presence_status, rating, avg_reply_minutes
    ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
  ''');
  for (final i in instructors) {
    instStmt.execute([
      i.$1,
      i.$2,
      i.$3,
      i.$4,
      i.$5,
      i.$6,
      jsonEncode(i.$7),
      i.$8,
      i.$9,
      i.$10,
      i.$11,
      i.$12,
    ]);
  }
  instStmt.dispose();

  // Generate 5-minute slots across upcoming days for each instructor.
  final now = DateTime.now();
  final dates = List.generate(4, (offset) {
    final d = now.add(Duration(days: offset));
    return '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  });

  final baseHours = <String, int>{
    'inst_karimov': 14,
    'inst_rashidova': 10,
    'inst_yusupov': 15,
    'inst_aliyeva': 11,
    'inst_tursunov': 16,
    'inst_kadirova': 13,
  };

  final slotStmt = db.prepare('''
    INSERT OR IGNORE INTO slots (
      id, instructor_id, date, start_time, end_time, duration_minutes, is_booked, booking_id
    ) VALUES (?, ?, ?, ?, ?, 5, ?, ?)
  ''');

  String? seededKarimovSlot1;
  String? seededKarimovSlot2;
  String? seededRashidovaSlot;

  for (final inst in instructors) {
    final instId = inst.$1;
    final startHour = baseHours[instId] ?? 14;
    for (var dayIdx = 0; dayIdx < dates.length; dayIdx++) {
      final dateStr = dates[dayIdx];
      // Twelve 5-minute slots per 1-hour block (e.g., 14:00..15:00)
      for (var step = 0; step < 12; step++) {
        final totalStartMinutes = startHour * 60 + step * 5;
        final totalEndMinutes = totalStartMinutes + 5;
        final startTime = _fmtMin(totalStartMinutes);
        final endTime = _fmtMin(totalEndMinutes);
        final slotId = '${instId}_${dateStr}_$step';

        var isBooked = 0;
        String? bookingId;

        if (instId == 'inst_karimov' && dayIdx == 0 && (step == 0 || step == 1)) {
          isBooked = 1;
          bookingId = 'bk_seed_1';
          if (step == 0) seededKarimovSlot1 = slotId;
          if (step == 1) seededKarimovSlot2 = slotId;
        } else if (instId == 'inst_rashidova' && dayIdx == 1 && step == 2) {
          isBooked = 1;
          bookingId = 'bk_seed_2';
          seededRashidovaSlot = slotId;
        } else if (step == 5 && dayIdx == 0 && instId == 'inst_yusupov') {
          isBooked = 1;
          bookingId = 'bk_seed_3';
        }

        slotStmt.execute([
          slotId,
          instId,
          dateStr,
          startTime,
          endTime,
          isBooked,
          bookingId,
        ]);
      }
    }
  }
  slotStmt.dispose();

  final bookingStmt = db.prepare('''
    INSERT OR IGNORE INTO bookings (
      id, instructor_id, instructor_name, room, slot_ids_json, date, start_time, end_time,
      duration_minutes, topic_category, reason, prep_notes, status, created_at
    ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
  ''');

  bookingStmt.execute([
    'bk_seed_1',
    'inst_karimov',
    'Dr. A. Karimov',
    'Room 305',
    jsonEncode([seededKarimovSlot1 ?? 's1', seededKarimovSlot2 ?? 's2']),
    dates[0],
    '14:00',
    '14:10',
    10,
    'Project Scope',
    'Quick review of 5-minute slot Riverpod state structure for Team KIWI.',
    'Bring architecture diagram and go_router paths.',
    'confirmed',
    now.toIso8601String(),
  ]);

  bookingStmt.execute([
    'bk_seed_2',
    'inst_rashidova',
    'Prof. N. Rashidova',
    'Room 214',
    jsonEncode([seededRashidovaSlot ?? 's3']),
    dates[1],
    '10:10',
    '10:15',
    5,
    'Database Design',
    'Verify foreign key indexing on 5-minute slots table in SQLite.',
    'Ask about composite index on (instructor_id, date).',
    'confirmed',
    now.toIso8601String(),
  ]);

  bookingStmt.execute([
    'bk_seed_3',
    'inst_yusupov',
    'Dr. S. Yusupov',
    'Room 410',
    jsonEncode(['inst_yusupov_${dates[0]}_5']),
    dates[0],
    '15:25',
    '15:30',
    5,
    'Exam Prep',
    'Clarify Dijkstra complexity edge case from Lab 6.',
    'Reviewed lecture slides 12-15.',
    'completed',
    now.subtract(const Duration(days: 2)).toIso8601String(),
  ]);
  bookingStmt.dispose();

  final reqStmt = db.prepare('''
    INSERT OR IGNORE INTO instructor_requests (
      id, instructor_id, instructor_name, preferred_date, preferred_time,
      duration_minutes, reason, status, instructor_reply, created_at
    ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
  ''');
  reqStmt.execute([
    'req_seed_1',
    'inst_rashidova',
    'Prof. N. Rashidova',
    dates[2],
    '11:30',
    10,
    'Need extra 10-min feedback on SQLite migration script before sprint demo.',
    'pending',
    '',
    now.toIso8601String(),
  ]);
  reqStmt.execute([
    'req_seed_2',
    'inst_yusupov',
    'Dr. S. Yusupov',
    dates[3],
    '16:15',
    5,
    'Quick 5-min check on recursion tree proof.',
    'accepted',
    'Confirmed for Room 410 at 16:15.',
    now.subtract(const Duration(days: 1)).toIso8601String(),
  ]);
  reqStmt.dispose();

  final revStmt = db.prepare('''
    INSERT OR IGNORE INTO reviews (
      id, instructor_id, booking_id, rating, comment, helpful_tag, created_at
    ) VALUES (?, ?, ?, ?, ?, ?, ?)
  ''');
  revStmt.execute([
    'rev_seed_1',
    'inst_yusupov',
    'bk_seed_3',
    5,
    '5-minute slot was plenty to resolve my graph complexity question!',
    '5 min was enough',
    now.subtract(const Duration(days: 1)).toIso8601String(),
  ]);
  revStmt.dispose();
}

String _fmtMin(int totalMinutes) {
  final h = (totalMinutes ~/ 60).toString().padLeft(2, '0');
  final m = (totalMinutes % 60).toString().padLeft(2, '0');
  return '$h:$m';
}
