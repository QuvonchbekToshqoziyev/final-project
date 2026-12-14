import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:office_hours_app/core/validators.dart';
import 'package:office_hours_app/data/embedded_dart_server.dart';
import 'package:office_hours_app/data/local_database.dart';
import 'package:office_hours_app/data/preferences_service.dart';
import 'package:office_hours_app/models/booking.dart';
import 'package:office_hours_app/screens/bookings/book_slot_screen.dart';
import 'package:office_hours_app/state/app_dependencies_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_helpers.dart';

void main() {
  group('Booking Validation & SQLite Persistence', () {
    test('AppValidators.bookingReason enforces at least 10 characters', () {
      expect(AppValidators.bookingReason(''), isNotNull);
      expect(AppValidators.bookingReason('short'), contains('10 characters'));
      expect(AppValidators.bookingReason('Need help debugging Riverpod provider'), isNull);
    });

    test('LocalDatabase persists created booking and frees slot on cancel', () async {
      final db = await LocalDatabase.open(inMemory: true);
      addTearDown(db.close);

      final slots = await db.getInstructorSlots('inst_aliyeva');
      final freeSlot = slots.firstWhere((s) => !s.isBooked);

      final booking = Booking(
        id: 'bk_unit_1',
        instructorId: 'inst_aliyeva',
        instructorName: 'Ms. D. Aliyeva',
        room: 'Room 118',
        slotIds: [freeSlot.id],
        date: freeSlot.date,
        startTime: freeSlot.startTime,
        endTime: freeSlot.endTime,
        durationMinutes: 5,
        topicCategory: 'Code Review',
        reason: 'Review UML class diagram for Team KIWI booking module.',
        prepNotes: '',
        status: BookingStatus.confirmed,
        createdAt: DateTime.now().toIso8601String(),
      );

      await db.createBooking(booking);
      final all = await db.getBookings();
      expect(all.any((b) => b.id == 'bk_unit_1'), isTrue);

      await db.updateBookingStatus('bk_unit_1', BookingStatus.cancelled);
      final afterCancel = await db.getInstructorSlots('inst_aliyeva');
      final released = afterCancel.firstWhere((s) => s.id == freeSlot.id);
      expect(released.isBooked, isFalse);
    });

    testWidgets('BookSlotScreen shows validation message when reason is too short', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = PreferencesService(await SharedPreferences.getInstance());
      final db = (await tester.runAsync(() => LocalDatabase.open(inMemory: true)))!;
      final server = EmbeddedDartServer(db);
      addTearDown(() => tester.runAsync(db.close));

      final slots = (await tester.runAsync(() => db.getInstructorSlots('inst_karimov')))!;
      final freeSlot = slots.firstWhere((s) => !s.isBooked);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appBootstrapProvider.overrideWithValue(
              AppBootstrap(
                prefs: prefs,
                localDb: db,
                embeddedServer: server,
                httpClient: createMockApiClient(db),
              ),
            ),
          ],
          child: MaterialApp(
            home: BookSlotScreen(
              instructorId: 'inst_karimov',
              slotId: freeSlot.id,
            ),
          ),
        ),
      );
      await pumpRealAsync(tester);

      await tester.enterText(find.byType(TextFormField).first, 'hi');
      final confirmBtn = find.text('Confirm 5-Min Booking');
      await tester.ensureVisible(confirmBtn);
      await tester.pumpAndSettle();
      await tester.tap(confirmBtn);
      await tester.pump();

      expect(find.text('Reason must be at least 10 characters (2/10).'), findsOneWidget);
    });
  });
}
