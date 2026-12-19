import 'package:flutter_test/flutter_test.dart';
import 'package:noct/features/clock/clock_settings.dart';
import 'package:noct/features/clock/clock_utils.dart';

void main() {
  group('DigitalClockSettings', () {
    final sample = DateTime(2026, 12, 18, 14, 5, 9);

    test('formats 12-hour time without and with seconds', () {
      const base = DigitalClockSettings(
        timeFormat: .standard,
        showSeconds: false,
      );
      expect(base.formatTime(sample), '2:05');

      final withSeconds = base.copyWith(showSeconds: true);
      expect(withSeconds.formatTime(sample), '2:05:09');
    });

    test('formats 24-hour time without and with seconds', () {
      const base = DigitalClockSettings(
        timeFormat: .military,
        showSeconds: false,
      );
      expect(base.formatTime(sample), '14:05');

      final withSeconds = base.copyWith(showSeconds: true);
      expect(withSeconds.formatTime(sample), '14:05:09');
    });

    test('formats AM/PM only in 12-hour mode when enabled', () {
      const standardOn = DigitalClockSettings(
        timeFormat: .standard,
        showAmPm: true,
      );
      expect(standardOn.formatAmPm(sample), 'PM');

      const standardOff = DigitalClockSettings(
        timeFormat: .standard,
        showAmPm: false,
      );
      expect(standardOff.formatAmPm(sample), isNull);

      const military = DigitalClockSettings(
        timeFormat: .military,
        showAmPm: true,
      );
      expect(military.formatAmPm(sample), isNull);
    });
  });

  group('ClockSettings serialization', () {
    test('round-trips all sealed subtypes via toJson/fromJson', () {
      const digital = DigitalClockSettings(
        style: .stacked,
        timeFormat: .military,
        showSeconds: true,
        showAmPm: false,
      );
      const analog = AnalogClockSettings(showSeconds: true);
      const word = WordClockSettings(
        timeFormat: .military,
        showSeconds: true,
      );

      expect(ClockSettings.fromJson(digital.toJson()), digital);
      expect(ClockSettings.fromJson(analog.toJson()), analog);
      expect(ClockSettings.fromJson(word.toJson()), word);
    });

    test('preserves compatible options when switching variants', () {
      const initial = DigitalClockSettings(
        style: .digital,
        timeFormat: .military,
        showSeconds: true,
        showAmPm: false,
      );

      final analog = initial.withVariant(.analog);
      expect(analog, const AnalogClockSettings(showSeconds: true));

      final word = initial.withVariant(.word);
      expect(
        word,
        const WordClockSettings(timeFormat: .military, showSeconds: true),
      );

      final editorial = initial.withVariant(.editorial);
      expect(
        editorial,
        const DigitalClockSettings(
          style: .editorial,
          timeFormat: .military,
          showSeconds: true,
          showAmPm: false,
        ),
      );
    });

    test('throws ArgumentError on unknown type', () {
      expect(
        () => ClockSettings.fromJson({'type': 'unknown'}),
        throwsArgumentError,
      );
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
