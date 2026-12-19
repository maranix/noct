import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:noct/core/clock/clock_service.dart';

/// Tracks the current calendar date using the shared [ClockService].
///
/// Only emits when the calendar day changes (year, month, or day), avoiding
/// unnecessary rebuilds on minute/second ticks while still updating immediately
/// at midnight.
final class DateCubit(final ClockService _clock) extends Cubit<DateTime> {
  this : super(.now()) {
    _subscription = _clock.ticker.listen(_onTick);
  }

  StreamSubscription<DateTime>? _subscription;

  void start() {
    _clock.start();
  }

  void _onTick(DateTime now) {
    if (now.year == state.year &&
        now.month == state.month &&
        now.day == state.day) {
      return;
    }

    emit(now);
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
