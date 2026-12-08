import 'package:analyzer_kit_annotation/analyzer_kit_annotation.dart';

/// Immutable snapshot of the current time and date formatted for display.
@overrideEquality
final class const ClockState({
  required final DateTime timestamp,
  final bool use24HourFormat = false,
}) {
  static const List<String> _weekdays = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  String get formattedHour {
    if (use24HourFormat) {
      return timestamp.hour.toString().padLeft(2, '0');
    }
    final hour12 = timestamp.hour % 12 == 0 ? 12 : timestamp.hour % 12;
    return hour12.toString();
  }

  String get formattedMinute => timestamp.minute.toString().padLeft(2, '0');

  String? get periodLabel {
    if (use24HourFormat) return null;
    return timestamp.hour < 12 ? 'AM' : 'PM';
  }

  String get formattedWeekday => _weekdays[timestamp.weekday - 1];

  String get formattedMonth => _months[timestamp.month - 1];

  String get formattedDay => timestamp.day.toString();

  String get formattedYear => timestamp.year.toString();

  String get formattedDate => '$formattedWeekday, $formattedMonth $formattedDay';

  @override
  int get hashCode => Object.hash(timestamp, use24HourFormat);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ClockState &&
        other.timestamp == timestamp &&
        other.use24HourFormat == use24HourFormat;
  }
}
