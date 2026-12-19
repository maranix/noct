import 'package:intl/intl.dart';
import 'package:noct/core/annotations.dart';

/// A pre-configured date format combination shown in [DateSettingsSheet].
final class const DatePreset({
  required final String label,
  required final DateSettings settings,
});

/// Configuration options for [DateTile] supporting arbitrary `intl`
/// [DateFormat] patterns with an optional secondary line.
@equatable
@CopyWith(nullable: true)
@serialize
@deserialize
final class const DateSettings({
  final String primaryPattern = 'd',
  final String? secondaryPattern = 'MMMM',
  final bool uppercaseSecondary = true,
}) {
  /// Default preset for [Tile.day] (e.g. "FRI" / "Friday").
  static const dayDefault = DateSettings(
    primaryPattern: 'EEEE',
    secondaryPattern: 'EEE',
  );

  /// Default preset for [Tile.date] (e.g. "DECEMBER" / "18").
  static const dateDefault = DateSettings(
    primaryPattern: 'd',
    secondaryPattern: 'MMMM',
  );

  /// Curated presets for users who prefer not to write raw `intl` patterns.
  static const presets = <DatePreset>[
    DatePreset(label: 'Day', settings: dayDefault),
    DatePreset(label: 'Date', settings: dateDefault),
    DatePreset(
      label: 'Day & Date',
      settings: DateSettings(
        primaryPattern: 'MMM d',
        secondaryPattern: 'EEE',
      ),
    ),
    DatePreset(
      label: 'Weekday & Date',
      settings: DateSettings(
        primaryPattern: 'EEEE, MMM d',
        secondaryPattern: null,
      ),
    ),
    DatePreset(
      label: 'Full Date',
      settings: DateSettings(
        primaryPattern: 'MMMM d, y',
        secondaryPattern: 'EEEE',
      ),
    ),
    DatePreset(
      label: 'Compact',
      settings: DateSettings(
        primaryPattern: 'dd',
        secondaryPattern: 'MMM',
      ),
    ),
    DatePreset(
      label: 'ISO Date',
      settings: DateSettings(
        primaryPattern: 'yyyy-MM-dd',
        secondaryPattern: null,
      ),
    ),
    DatePreset(
      label: 'Month & Year',
      settings: DateSettings(
        primaryPattern: 'MMMM y',
        secondaryPattern: null,
      ),
    ),
    DatePreset(
      label: 'Quarter',
      settings: DateSettings(
        primaryPattern: 'y',
        secondaryPattern: 'QQQ',
      ),
    ),
    DatePreset(
      label: 'Day of Year',
      settings: DateSettings(
        primaryPattern: 'D',
        secondaryPattern: 'y',
      ),
    ),
  ];

  /// Reference URL for `intl` [DateFormat] pattern syntax.
  static const intlDocsUrl =
      'https://pub.dev/documentation/intl/latest/intl/DateFormat-class.html';

  /// Formats [date] using [primaryPattern]. Returns `null` if the pattern is
  /// empty or invalid.
  String? formatPrimary(DateTime date) => tryFormat(primaryPattern, date);

  /// Formats [date] using [secondaryPattern], applying [uppercaseSecondary]
  /// when enabled. Returns `null` if absent, empty, or invalid.
  String? formatSecondary(DateTime date) {
    final pattern = secondaryPattern;
    if (pattern == null || pattern.trim().isEmpty) return null;

    final formatted = tryFormat(pattern, date);
    if (formatted == null) return null;
    return uppercaseSecondary ? formatted.toUpperCase() : formatted;
  }

  /// Safely formats [date] with an arbitrary `intl` [pattern].
  static String? tryFormat(String pattern, DateTime date) {
    if (pattern.trim().isEmpty) return null;
    try {
      final formatted = DateFormat(pattern).format(date);
      return formatted.isEmpty ? null : formatted;
    } on FormatException {
      return null;
    } on ArgumentError {
      return null;
    }
  }

  /// Whether [primaryPattern] consists solely of numeric tokens/separators,
  /// used to pick tabular sans-serif vs editorial serif display styling.
  bool get isPrimaryNumeric {
    final stripped = primaryPattern.replaceAll(RegExp(r"[\s\-/.,:']"), '');
    if (stripped.isEmpty) return false;
    return RegExp(r'^[dMyYD]+$').hasMatch(stripped);
  }

  Map<String, dynamic> toMap() => {
    'primaryPattern': primaryPattern,
    'secondaryPattern': secondaryPattern,
    'uppercaseSecondary': uppercaseSecondary,
  };

  factory DateSettings.fromMap(Map<String, dynamic> map) => DateSettings(
    primaryPattern: map['primaryPattern'] as String? ?? 'd',
    secondaryPattern: map['secondaryPattern'] as String?,
    uppercaseSecondary: map['uppercaseSecondary'] as bool? ?? true,
  );

  @override
  int get hashCode =>
      Object.hash(primaryPattern, secondaryPattern, uppercaseSecondary);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DateSettings &&
          primaryPattern == other.primaryPattern &&
          secondaryPattern == other.secondaryPattern &&
          uppercaseSecondary == other.uppercaseSecondary;

  @override
  String toString() =>
      'DateSettings(primaryPattern: $primaryPattern, '
      'secondaryPattern: $secondaryPattern, '
      'uppercaseSecondary: $uppercaseSecondary)';

  DateSettings copyWith({
    String? primaryPattern,
    String? Function()? secondaryPattern,
    bool? uppercaseSecondary,
  }) => DateSettings(
    primaryPattern: primaryPattern ?? this.primaryPattern,
    secondaryPattern: secondaryPattern != null
        ? secondaryPattern()
        : this.secondaryPattern,
    uppercaseSecondary: uppercaseSecondary ?? this.uppercaseSecondary,
  );
}
