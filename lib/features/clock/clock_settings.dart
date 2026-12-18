import 'package:intl/intl.dart';
import 'package:noct/core/annotations.dart';
import 'package:noct/core/clock/clock_service.dart';

/// Configuration options for a clock tile.
@equatable
@copyWith
final class const ClockSettings({
  final TimeFormat timeFormat = .standard,
  final bool showSeconds = false,
  final bool showAmPm = true,
}) {
  static final _time12 = DateFormat('h:mm');
  static final _time12WithSeconds = DateFormat('h:mm:ss');
  static final _time24 = DateFormat('HH:mm');
  static final _time24WithSeconds = DateFormat('HH:mm:ss');
  static final _amPm = DateFormat('a');

  /// Formats [time] according to [timeFormat] and [showSeconds].
  String formatTime(DateTime time) => switch ((timeFormat, showSeconds)) {
    (.standard, false) => _time12.format(time),
    (.standard, true) => _time12WithSeconds.format(time),
    (.military, false) => _time24.format(time),
    (.military, true) => _time24WithSeconds.format(time),
  };

  /// Formats the AM/PM indicator when [timeFormat] is [TimeFormat.standard]
  /// and [showAmPm] is enabled.
  String? formatAmPm(DateTime time) {
    if (timeFormat != .standard || !showAmPm) return null;
    return _amPm.format(time);
  }

  @override
  int get hashCode => Object.hash(timeFormat, showSeconds, showAmPm);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ClockSettings &&
          timeFormat == other.timeFormat &&
          showSeconds == other.showSeconds &&
          showAmPm == other.showAmPm;

  @override
  String toString() =>
      'ClockSettings(timeFormat: $timeFormat, showSeconds: $showSeconds, '
      'showAmPm: $showAmPm)';

  ClockSettings copyWith({
    TimeFormat? timeFormat,
    bool? showSeconds,
    bool? showAmPm,
  }) => ClockSettings(
    timeFormat: timeFormat ?? this.timeFormat,
    showSeconds: showSeconds ?? this.showSeconds,
    showAmPm: showAmPm ?? this.showAmPm,
  );
}
