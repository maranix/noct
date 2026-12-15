import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:noct/core/clock/clock_service.dart';

final class ClockCubit(final ClockService _clock) extends Cubit<DateTime> {
  this : super(.now()) {
    _initializeTickListener();
  }

  StreamSubscription<DateTime>? _clockTicker;

  void startTicker() {
    _clock.start();
  }

  void pauseTicker() {
    _clock.pause();
  }

  void updateTickSchedule(ClockTickSchedule schedule) {
    _clock.setTickSchedule(schedule);
  }

  void _initializeTickListener() {
    _clockTicker = _clock.ticker.listen(emit);
  }

  @override
  Future<void> close() async {
    await Future.wait([
      ?_clockTicker?.cancel(),
      _clock.dispose(),
    ]);

    return super.close();
  }
}
