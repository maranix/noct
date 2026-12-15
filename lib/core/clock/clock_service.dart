import 'dart:async';

enum TimeFormat {
  /// Standard style 12 Hour clock [12:00 AM - 11:00 PM]
  standard,

  /// Military style 24 Hour clock instead of 12 [00::00 AM - 23:00 PM]
  military,
}

enum ClockTickSchedule {
  hour,
  minute,
  second,
  millisecond,
}

abstract interface class ClockService {
  ClockTickSchedule get tickSchedule;

  Stream<DateTime> get ticker;

  bool get isRunning;

  /// Starts the [ticker]
  ///
  /// Throws [StateError] if [dispose] was called previously.
  void start();

  void pause();

  void setTickSchedule(ClockTickSchedule tick);

  Future<void> dispose();
}

final class DefaultClockService({
  var ClockTickSchedule _tickSchedule = .minute,
}) implements ClockService {
  Timer? _scheduler;

  final StreamController<DateTime> _ticker = .broadcast();

  @override
  ClockTickSchedule get tickSchedule => _tickSchedule;

  @override
  Stream<DateTime> get ticker => _ticker.stream;

  @override
  bool get isRunning => (_scheduler != null && _scheduler!.isActive);

  @override
  void start() {
    if (isRunning) return;

    _ticker.add(DateTime.now());
    _scheduleNextTick();
  }

  @override
  void pause() {
    if (!isRunning) return;

    _scheduler?.cancel();
  }

  @override
  void setTickSchedule(ClockTickSchedule tick) {
    if (_tickSchedule == tick) return;

    _tickSchedule = tick;

    // Only schedule next tick on tickSchedule change if scheduler is running
    if (_scheduler?.isActive ?? false) {
      _scheduleNextTick();
    }
  }

  @override
  Future<void> dispose() async {
    _scheduler?.cancel();
    await _ticker.close();
  }

  void _scheduleNextTick() {
    _scheduler?.cancel();
    if (_ticker.isClosed) return;

    final now = DateTime.now();
    final nextTick = _nextTickSchedule(now);

    _scheduler = Timer(nextTick, () {
      if (_ticker.isClosed) {
        throw StateError(
          "Bad State: An event dispatch was requested on a disposed ClockService.",
        );
      }

      _ticker.add(DateTime.now());

      _scheduleNextTick();
    });
  }

  Duration _nextTickSchedule(DateTime since) {
    final DateTime next = switch (_tickSchedule) {
      .hour => .new(
        since.year,
        since.month,
        since.day,
        since.hour + 1,
      ),
      .minute => .new(
        since.year,
        since.month,
        since.day,
        since.hour,
        since.minute + 1,
      ),
      .second => .new(
        since.year,
        since.month,
        since.day,
        since.hour,
        since.minute,
        since.second + 1,
      ),
      .millisecond => .new(
        since.year,
        since.month,
        since.day,
        since.hour,
        since.minute,
        since.second,
        since.millisecond + 1,
      ),
    };

    final delta = next.difference(since);
    return delta.isNegative ? .zero : delta;
  }
}
