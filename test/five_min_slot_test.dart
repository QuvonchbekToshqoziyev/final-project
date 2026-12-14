import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:office_hours_app/core/date_time_utils.dart';
import 'package:office_hours_app/models/office_slot.dart';
import 'package:office_hours_app/widgets/five_min_slot_tile.dart';

void main() {
  group('5-Minute Slot Engine', () {
    test('generateFiveMinuteWindows creates 12 consecutive 5-minute windows per hour', () {
      final windows = DateTimeUtils.generateFiveMinuteWindows(startHour: 14, durationBlocks: 12);
      expect(windows.length, 12);
      expect(windows.first, ('14:00', '14:05'));
      expect(windows.last, ('14:55', '15:00'));
    });

    test('areConsecutive validates contiguous 5-min blocks and rejects gaps', () {
      const s1 = OfficeSlot(
        id: '1',
        instructorId: 'inst_karimov',
        date: '2026-12-01',
        startTime: '14:00',
        endTime: '14:05',
      );
      const s2 = OfficeSlot(
        id: '2',
        instructorId: 'inst_karimov',
        date: '2026-12-01',
        startTime: '14:05',
        endTime: '14:10',
      );
      const s4 = OfficeSlot(
        id: '4',
        instructorId: 'inst_karimov',
        date: '2026-12-01',
        startTime: '14:15',
        endTime: '14:20',
      );

      expect(OfficeSlot.areConsecutive([s2, s1]), isTrue);
      expect(OfficeSlot.areConsecutive([s1, s4]), isFalse);

      final summary = OfficeSlot.summarizeSelection([s2, s1]);
      expect(summary.startTime, '14:00');
      expect(summary.endTime, '14:10');
      expect(summary.durationMinutes, 10);
    });

    testWidgets('FiveMinSlotTile displays time and disables booked slots', (tester) async {
      var tapped = false;
      const openSlot = OfficeSlot(
        id: 'open',
        instructorId: 'inst_karimov',
        date: '2026-12-01',
        startTime: '14:20',
        endTime: '14:25',
      );
      const bookedSlot = OfficeSlot(
        id: 'booked',
        instructorId: 'inst_karimov',
        date: '2026-12-01',
        startTime: '14:25',
        endTime: '14:30',
        isBooked: true,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Row(
              children: [
                FiveMinSlotTile(slot: openSlot, isSelected: false, onTap: () => tapped = true),
                FiveMinSlotTile(slot: bookedSlot, isSelected: false, onTap: () {}),
              ],
            ),
          ),
        ),
      );

      expect(find.text('14:20'), findsOneWidget);
      expect(find.text('5 min'), findsOneWidget);
      expect(find.text('Booked'), findsOneWidget);

      await tester.tap(find.text('14:20'));
      expect(tapped, isTrue);
    });
  });
}
