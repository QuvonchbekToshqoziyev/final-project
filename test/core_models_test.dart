import 'package:flutter_test/flutter_test.dart';
import 'package:office_hours_app/core/date_time_utils.dart';
import 'package:office_hours_app/core/validators.dart';
import 'package:office_hours_app/models/office_slot.dart';

void main() {
  test('AppValidators.bookingReason enforces at least 10 characters', () {
    expect(AppValidators.bookingReason(''), isNotNull);
    expect(AppValidators.bookingReason('short'), contains('10 characters'));
    expect(AppValidators.bookingReason('Need help with 5-minute slot layout'), isNull);
  });

  test('DateTimeUtils generates twelve 5-minute windows per hour', () {
    final windows = DateTimeUtils.generateFiveMinuteWindows(startHour: 14, durationBlocks: 12);
    expect(windows.length, 12);
    expect(windows.first, ('14:00', '14:05'));
    expect(windows.last, ('14:55', '15:00'));
  });

  test('OfficeSlot.areConsecutive validates contiguous 5-minute selections', () {
    const s1 = OfficeSlot(
      id: '1',
      instructorId: 'inst_karimov',
      date: '2026-12-06',
      startTime: '14:00',
      endTime: '14:05',
    );
    const s2 = OfficeSlot(
      id: '2',
      instructorId: 'inst_karimov',
      date: '2026-12-06',
      startTime: '14:05',
      endTime: '14:10',
    );
    expect(OfficeSlot.areConsecutive([s2, s1]), isTrue);
    final summary = OfficeSlot.summarizeSelection([s2, s1]);
    expect(summary.durationMinutes, 10);
  });
}
