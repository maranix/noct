import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:noct/core/clock/clock_service.dart';
import 'package:noct/features/date/bloc/date_cubit.dart';
import 'package:noct/features/date/date_settings.dart';

final class _FakeClockService implements ClockService {
  final _controller = StreamController<DateTime>.broadcast();

  @override
  ClockTickSchedule tickSchedule = .minute;

  @override
  bool isRunning = false;

  @override
  Stream<DateTime> get ticker => _controller.stream;

  void emit(DateTime time) => _controller.add(time);

  @override
  void start() {
    isRunning = true;
  }

  @override
  void pause() {
    isRunning = false;
  }

  @override
  void setTickSchedule(ClockTickSchedule tick) {
    tickSchedule = tick;
  }

  @override
  Future<void> dispose() => _controller.close();
}

void main() {
  group('DateSettings', () {
    final sample = DateTime(2026, 12, 18);

    test('formats day and date defaults', () {
      expect(DateSettings.dayDefault.formatSecondary(sample), 'FRI');
      expect(DateSettings.dayDefault.formatPrimary(sample), 'Friday');
      expect(DateSettings.dateDefault.formatSecondary(sample), 'DECEMBER');
      expect(DateSettings.dateDefault.formatPrimary(sample), '18');
    });

    test('supports custom intl patterns and optional secondary line', () {
      const custom = DateSettings(
        primaryPattern: 'yyyy-MM-dd',
        secondaryPattern: 'QQQ',
        uppercaseSecondary: false,
      );
      expect(custom.formatPrimary(sample), '2026-12-18');
      expect(custom.formatSecondary(sample), 'Q4');
      expect(custom.isPrimaryNumeric, isTrue);

      const single = DateSettings(
        primaryPattern: 'EEEE, MMM d',
        secondaryPattern: null,
      );
      expect(single.formatPrimary(sample), 'Friday, Dec 18');
      expect(single.formatSecondary(sample), isNull);
      expect(single.isPrimaryNumeric, isFalse);
    });

    test('returns null for empty or invalid patterns', () {
      expect(DateSettings.tryFormat('', sample), isNull);
      expect(DateSettings.tryFormat("'unterminated", sample), isNull);
    });

    test('round-trips via toMap/fromMap', () {
      const settings = DateSettings(
        primaryPattern: 'MMMM d, y',
        secondaryPattern: 'EEEE',
        uppercaseSecondary: false,
      );
      expect(DateSettings.fromMap(settings.toMap()), settings);
    });
  });

  group('DateCubit', () {
    test('only emits when the calendar date changes', () async {
      final clock = _FakeClockService();
      final cubit = DateCubit(clock)..start();
      final emissions = <DateTime>[];
      final sub = cubit.stream.listen(emissions.add);

      final day1Morning = DateTime(2026, 12, 18, 9, 0);
      final day1Night = DateTime(2026, 12, 18, 23, 59);
      final day2Midnight = DateTime(2026, 12, 19, 0, 0);

      clock.emit(day1Morning);
      await Future<void>.delayed(Duration.zero);
      clock.emit(day1Night);
      await Future<void>.delayed(Duration.zero);
      clock.emit(day2Midnight);
      await Future<void>.delayed(Duration.zero);

      expect(emissions, [day1Morning, day2Midnight]);

      await sub.cancel();
      await cubit.close();
      await clock.dispose();
    });
  });
}
