import 'package:intl/intl.dart';
import 'package:noct/core/annotations.dart';
import 'package:noct/core/clock/clock_service.dart';

/// Base configuration options for clock tiles.
///
/// Sealed so each clock capability set only exposes settings it supports.
sealed class ClockSettings {
  const ClockSettings();

  /// Discriminator identifying this [ClockSettings] subtype in serialized form.
  String get type;

  /// Whether seconds should be displayed on the clock face.
  bool get showSeconds;

  /// Serializes this subtype's fields to a map for dynamic settings UI
  /// generation.
  Map<String, dynamic> toMap();

  /// Serializes this instance including its [type] discriminator for
  /// polymorphic persistence.
  Map<String, dynamic> toJson() => {'type': type, ...toMap()};

  /// Deserializes a [ClockSettings] subtype from [json].
  factory ClockSettings.fromJson(Map<String, dynamic> json) {
    final type = json['type'] as String?;
    return switch (type) {
      DigitalClockSettings.typeKey => DigitalClockSettings.fromMap(json),
      AnalogClockSettings.typeKey => AnalogClockSettings.fromMap(json),
      WordClockSettings.typeKey => WordClockSettings.fromMap(json),
      _ => throw ArgumentError.value(
        type,
        'type',
        'Unknown ClockSettings type',
      ),
    };
  }
}

/// Configuration for digital, editorial, and stacked clock faces.
@equatable
@copyWith
@serialize
@deserialize
final class const DigitalClockSettings({
  final TimeFormat timeFormat = .standard,
  @override final bool showSeconds = false,
  final bool showAmPm = true,
}) extends ClockSettings {
  static const typeKey = 'digital';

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
  String get type => typeKey;

  @override
  Map<String, dynamic> toMap() => {
    'timeFormat': timeFormat.name,
    'showSeconds': showSeconds,
    'showAmPm': showAmPm,
  };

  factory DigitalClockSettings.fromMap(Map<String, dynamic> map) =>
      DigitalClockSettings(
        timeFormat: map['timeFormat'] is String
            ? TimeFormat.values.byName(map['timeFormat'] as String)
            : .standard,
        showSeconds: map['showSeconds'] as bool? ?? false,
        showAmPm: map['showAmPm'] as bool? ?? true,
      );

  @override
  int get hashCode => Object.hash(timeFormat, showSeconds, showAmPm);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DigitalClockSettings &&
          timeFormat == other.timeFormat &&
          showSeconds == other.showSeconds &&
          showAmPm == other.showAmPm;

  @override
  String toString() =>
      'DigitalClockSettings(timeFormat: $timeFormat, '
      'showSeconds: $showSeconds, showAmPm: $showAmPm)';

  DigitalClockSettings copyWith({
    TimeFormat? timeFormat,
    bool? showSeconds,
    bool? showAmPm,
  }) => DigitalClockSettings(
    timeFormat: timeFormat ?? this.timeFormat,
    showSeconds: showSeconds ?? this.showSeconds,
    showAmPm: showAmPm ?? this.showAmPm,
  );
}

/// Configuration for the analog clock face.
@equatable
@copyWith
@serialize
@deserialize
final class const AnalogClockSettings({
  @override final bool showSeconds = false,
}) extends ClockSettings {
  static const typeKey = 'analog';

  @override
  String get type => typeKey;

  @override
  Map<String, dynamic> toMap() => {
    'showSeconds': showSeconds,
  };

  factory AnalogClockSettings.fromMap(Map<String, dynamic> map) =>
      AnalogClockSettings(
        showSeconds: map['showSeconds'] as bool? ?? false,
      );

  @override
  int get hashCode => showSeconds.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AnalogClockSettings && showSeconds == other.showSeconds;

  @override
  String toString() => 'AnalogClockSettings(showSeconds: $showSeconds)';

  AnalogClockSettings copyWith({bool? showSeconds}) => AnalogClockSettings(
    showSeconds: showSeconds ?? this.showSeconds,
  );
}

/// Configuration for the word clock face.
@equatable
@copyWith
@serialize
@deserialize
final class const WordClockSettings({
  final TimeFormat timeFormat = .standard,
  @override final bool showSeconds = false,
}) extends ClockSettings {
  static const typeKey = 'word';

  @override
  String get type => typeKey;

  @override
  Map<String, dynamic> toMap() => {
    'timeFormat': timeFormat.name,
    'showSeconds': showSeconds,
  };

  factory WordClockSettings.fromMap(Map<String, dynamic> map) =>
      WordClockSettings(
        timeFormat: map['timeFormat'] is String
            ? TimeFormat.values.byName(map['timeFormat'] as String)
            : .standard,
        showSeconds: map['showSeconds'] as bool? ?? false,
      );

  @override
  int get hashCode => Object.hash(timeFormat, showSeconds);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WordClockSettings &&
          timeFormat == other.timeFormat &&
          showSeconds == other.showSeconds;

  @override
  String toString() =>
      'WordClockSettings(timeFormat: $timeFormat, showSeconds: $showSeconds)';

  WordClockSettings copyWith({
    TimeFormat? timeFormat,
    bool? showSeconds,
  }) => WordClockSettings(
    timeFormat: timeFormat ?? this.timeFormat,
    showSeconds: showSeconds ?? this.showSeconds,
  );
}
