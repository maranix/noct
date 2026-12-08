import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:noct/core/storage/storage.dart';
import 'package:noct/features/clock/clock_state.dart';

/// Drives the live clock state, aligned to minute boundaries.
///
/// [use24HourFormat] sets the initial fallback value; any persisted value in
/// [KeyValueStore] takes priority once loaded.
final class ClockController extends ChangeNotifier {
  ClockController(this._store, {bool use24HourFormat = false})
    : _use24HourFormat = use24HourFormat,
      _state = ClockState(
        timestamp: DateTime.now(),
        use24HourFormat: use24HourFormat,
      ) {
    _load();
    _scheduleNextTick();
  }

  final KeyValueStore _store;
  Timer? _timer;
  ClockState _state;
  bool _use24HourFormat;

  ClockState get state => _state;
  bool get use24HourFormat => _use24HourFormat;

  /// Loads persisted preferences from local storage, overriding the constructor
  /// fallback when a saved value exists.
  Future<void> _load() async {
    final saved = await _store.get(AppStorageKey.clockUse24Hour.key);
    if (saved != null && saved != _use24HourFormat) {
      _use24HourFormat = saved;
      _refreshState();
    }
  }

  Future<void> toggleTimeFormat() async {
    _use24HourFormat = !_use24HourFormat;
    _refreshState();
    await _store.set(AppStorageKey.clockUse24Hour.key, _use24HourFormat);
  }

  void _scheduleNextTick() {
    final now = DateTime.now();
    final msToNextMinute = (60 - now.second) * 1000 - now.millisecond;
    _timer = Timer(
      Duration(milliseconds: msToNextMinute <= 0 ? 60000 : msToNextMinute),
      _onTick,
    );
  }

  void _onTick() {
    _refreshState();
    _scheduleNextTick();
  }

  void _refreshState() {
    _state = ClockState(
      timestamp: DateTime.now(),
      use24HourFormat: _use24HourFormat,
    );
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _timer = null;
    super.dispose();
  }
}
