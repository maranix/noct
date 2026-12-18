import 'package:flutter_test/flutter_test.dart';
import 'package:noct/features/clock/clock_faces.dart';
import 'package:noct/features/clock/clock_settings.dart';

void main() {
  group('ClockSettings', () {
    final sample = DateTime(2026, 12, 18, 14, 5, 9);

    test('formats 12-hour time without and with seconds', () {
      const base = ClockSettings(timeFormat: .standard, showSeconds: false);
      expect(base.formatTime(sample), '2:05');

      final withSeconds = base.copyWith(showSeconds: true);
      expect(withSeconds.formatTime(sample), '2:05:09');
    });

    test('formats 24-hour time without and with seconds', () {
      const base = ClockSettings(timeFormat: .military, showSeconds: false);
      expect(base.formatTime(sample), '14:05');

      final withSeconds = base.copyWith(showSeconds: true);
      expect(withSeconds.formatTime(sample), '14:05:09');
    });

    test('formats AM/PM only in 12-hour mode when enabled', () {
      const standardOn = ClockSettings(timeFormat: .standard, showAmPm: true);
      expect(standardOn.formatAmPm(sample), 'PM');

      const standardOff = ClockSettings(timeFormat: .standard, showAmPm: false);
      expect(standardOff.formatAmPm(sample), isNull);

      const military = ClockSettings(timeFormat: .military, showAmPm: true);
      expect(military.formatAmPm(sample), isNull);
    });

    test('formats date when enabled', () {
      const on = ClockSettings(showDate: true);
      expect(on.formatDate(sample), 'Fri, Dec 18');

      const off = ClockSettings(showDate: false);
      expect(off.formatDate(sample), isNull);
    });
  });

  group('formatTimeInWords', () {
    test('formats common 5-minute intervals in 12-hour mode', () {
      expect(formatTimeInWords(DateTime(2026, 1, 1, 14, 0)), "two o'clock");
      expect(
        formatTimeInWords(DateTime(2026, 1, 1, 14, 15)),
        'quarter past two',
      );
      expect(formatTimeInWords(DateTime(2026, 1, 1, 14, 30)), 'half past two');
      expect(
        formatTimeInWords(DateTime(2026, 1, 1, 14, 45)),
        'quarter to three',
      );
      expect(formatTimeInWords(DateTime(2026, 1, 1, 23, 59)), "twelve o'clock");
    });

    test('supports 24-hour labels for noon and midnight', () {
      expect(
        formatTimeInWords(DateTime(2026, 1, 1, 0, 0), use24Hour: true),
        'midnight',
      );
      expect(
        formatTimeInWords(DateTime(2026, 1, 1, 12, 0), use24Hour: true),
        'noon',
      );
    });
  });
}
