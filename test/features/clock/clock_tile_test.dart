import 'dart:async';

import 'package:circuitry_flutter/circuitry_flutter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noct/core/clock/clock_service.dart';
import 'package:noct/core/di/di.dart';
import 'package:noct/core/layout/tile_controller.dart';
import 'package:noct/features/clock/clock.dart';
import 'package:noct/features/clock/clock_faces.dart';
import 'package:noct/features/date/date_tiles.dart';

final class _FakeClockService implements ClockService {
  _FakeClockService(this._now);

  final DateTime _now;
  final _controller = StreamController<DateTime>.broadcast();

  @override
  ClockTickSchedule tickSchedule = .minute;

  @override
  bool isRunning = false;

  @override
  Stream<DateTime> get ticker => _controller.stream;

  @override
  void start() {
    isRunning = true;
    _controller.add(_now);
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
  Future<void> dispose() async {
    await _controller.close();
  }
}

void main() {
  testWidgets('ClockTile opens settings sheet via TileController and updates format', (
    tester,
  ) async {
    final clockService = _FakeClockService(DateTime(2026, 12, 18, 14, 5, 9));
    final tileController = TileController();

    await tester.pumpWidget(
      CircuitProvider(
        tag: CircuitScope.root,
        wires: [
          Wire<ClockService>(() => clockService),
        ],
        builder: (_, state) => switch (state) {
          CircuitReady() => MaterialApp(
            home: Scaffold(
              body: ClockTile(
                controller: tileController,
                faceBuilder: (settings) => DigitalClockFace(settings: settings),
              ),
            ),
          ),
          _ => const SizedBox.shrink(),
        },
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('2:05'), findsOneWidget);

    tileController.invokeAction('settings');
    await tester.pumpAndSettle();

    expect(find.text('Clock Settings'), findsOneWidget);

    await tester.tap(find.text('24-Hour'));
    await tester.pumpAndSettle();
    expect(find.text('14:05'), findsOneWidget);

    await tester.tap(find.text('Show seconds'));
    await tester.pumpAndSettle();
    expect(find.text('14:05:09'), findsOneWidget);
    expect(clockService.tickSchedule, ClockTickSchedule.second);

    tileController.dispose();
    await clockService.dispose();
  });

  testWidgets('DayTile and DateTile display current weekday and date', (
    tester,
  ) async {
    final clockService = _FakeClockService(DateTime(2026, 12, 18, 14, 5));

    await tester.pumpWidget(
      CircuitProvider(
        tag: CircuitScope.root,
        wires: [
          Wire<ClockService>(() => clockService),
        ],
        builder: (_, state) => switch (state) {
          CircuitReady() => const MaterialApp(
            home: Scaffold(
              body: Column(
                children: [
                  Expanded(child: DayTile()),
                  Expanded(child: DateTile()),
                ],
              ),
            ),
          ),
          _ => const SizedBox.shrink(),
        },
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('FRI'), findsOneWidget);
    expect(find.text('Friday'), findsOneWidget);
    expect(find.text('DECEMBER'), findsOneWidget);
    expect(find.text('18'), findsOneWidget);

    await clockService.dispose();
  });
}
