/// Formats [time] into a natural English phrase rounded to 5-minute steps.
String formatTimeInWords(DateTime time, {bool use24Hour = false}) {
  const hourNames12 = [
    'twelve',
    'one',
    'two',
    'three',
    'four',
    'five',
    'six',
    'seven',
    'eight',
    'nine',
    'ten',
    'eleven',
  ];

  final roundedMinute = ((time.minute + 2) ~/ 5) * 5;
  final carryHour = roundedMinute == 60 ? 1 : 0;
  final effectiveMinute = roundedMinute == 60 ? 0 : roundedMinute;

  final baseHour24 = (time.hour + carryHour) % 24;
  final nextHour24 = (baseHour24 + 1) % 24;

  String hourLabel(int h24) {
    if (use24Hour) {
      if (h24 == 0) return 'midnight';
      if (h24 == 12) return 'noon';
      return h24.toString();
    }
    return hourNames12[h24 % 12];
  }

  final current = hourLabel(baseHour24);
  final next = hourLabel(nextHour24);

  return switch (effectiveMinute) {
    0 =>
      use24Hour && (baseHour24 == 0 || baseHour24 == 12)
          ? current
          : "$current o'clock",
    5 => 'five past $current',
    10 => 'ten past $current',
    15 => 'quarter past $current',
    20 => 'twenty past $current',
    25 => 'twenty-five past $current',
    30 => 'half past $current',
    35 => 'twenty-five to $next',
    40 => 'twenty to $next',
    45 => 'quarter to $next',
    50 => 'ten to $next',
    55 => 'five to $next',
    _ => "$current o'clock",
  };
}
