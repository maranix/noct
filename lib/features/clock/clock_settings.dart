import 'package:intl/intl.dart';
import 'package:noct/core/annotations.dart';
import 'package:noct/core/clock/clock_service.dart';

/// All selectable clock face variants inside [ClockTile].
enum ClockVariant(final String label) {
  digital('Digital'),
  editorial('Editorial'),
  analog('Analog'),
  stacked('Stacked'),
  word('Word'),
}

/// Visual layout styles supported by [DigitalClockSettings].
enum DigitalClockStyle {
  digital,
  editorial,
  stacked,
}

/// Base configuration options for clock tiles.
///
/// Sealed so each clock capability set only exposes settings it supports.
sealed class ClockSettings {
  const ClockSettings();

  /// Discriminator identifying this [ClockSettings] subtype in serialized form.
  String get type;

  /// Active clock face variant represented by these settings.
  ClockVariant get variant;

  /// Whether seconds should be displayed on the clock face.
  bool get showSeconds;

  /// Returns a [ClockSettings] instance for [target], preserving compatible
  /// options from the current settings.
  ClockSettings withVariant(ClockVariant target) {
    final timeFormat = switch (this) {
      DigitalClockSettings(:final timeFormat) => timeFormat,
      WordClockSettings(:final timeFormat) => timeFormat,
      AnalogClockSettings() => TimeFormat.standard,
    };
    final showAmPm = switch (this) {
      DigitalClockSettings(:final showAmPm) => showAmPm,
      _ => true,
    };

    return switch (target) {
      .digital => DigitalClockSettings(
        style: .digital,
        timeFormat: timeFormat,
        showSeconds: showSeconds,
        showAmPm: showAmPm,
      ),
      .editorial => DigitalClockSettings(
        style: .editorial,
        timeFormat: timeFormat,
        showSeconds: showSeconds,
        showAmPm: showAmPm,
      ),
      .stacked => DigitalClockSettings(
        style: .stacked,
        timeFormat: timeFormat,
        showSeconds: showSeconds,
        showAmPm: showAmPm,
      ),
      .analog => AnalogClockSettings(showSeconds: showSeconds),
      .word => WordClockSettings(
        timeFormat: timeFormat,
        showSeconds: showSeconds,
      ),
    };
  }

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
@dataClass
final class const DigitalClockSettings({
  final DigitalClockStyle style = .digital,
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

  @override
  String get type => typeKey;

  @override
  ClockVariant get variant => switch (style) {
    .digital => .digital,
    .editorial => .editorial,
    .stacked => .stacked,
  };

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
  Map<String, dynamic> toMap() => {
    'style': style.name,
    'timeFormat': timeFormat.name,
    'showSeconds': showSeconds,
    'showAmPm': showAmPm,
  };

  factory DigitalClockSettings.fromMap(Map<String, dynamic> map) =>
      DigitalClockSettings(
        style: map['style'] is String
            ? DigitalClockStyle.values.byName(map['style'] as String)
            : .digital,
        timeFormat: map['timeFormat'] is String
            ? TimeFormat.values.byName(map['timeFormat'] as String)
            : .standard,
        showSeconds: map['showSeconds'] as bool? ?? false,
        showAmPm: map['showAmPm'] as bool? ?? true,
      );

  @override
  int get hashCode => Object.hash(style, timeFormat, showSeconds, showAmPm);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DigitalClockSettings &&
          style == other.style &&
          timeFormat == other.timeFormat &&
          showSeconds == other.showSeconds &&
          showAmPm == other.showAmPm;

  @override
  String toString() =>
      'DigitalClockSettings(style: $style, timeFormat: $timeFormat, '
      'showSeconds: $showSeconds, showAmPm: $showAmPm)';

  DigitalClockSettings copyWith({
    DigitalClockStyle? style,
    TimeFormat? timeFormat,
    bool? showSeconds,
    bool? showAmPm,
  }) => DigitalClockSettings(
    style: style ?? this.style,
    timeFormat: timeFormat ?? this.timeFormat,
    showSeconds: showSeconds ?? this.showSeconds,
    showAmPm: showAmPm ?? this.showAmPm,
  );
}

/// Configuration for the analog clock face.
@dataClass
final class const AnalogClockSettings({
  @override final bool showSeconds = false,
}) extends ClockSettings {
  static const typeKey = 'analog';

  @override
  String get type => typeKey;

  @override
  ClockVariant get variant => .analog;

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
@dataClass
final class const WordClockSettings({
  final TimeFormat timeFormat = .standard,
  @override final bool showSeconds = false,
}) extends ClockSettings {
  static const typeKey = 'word';

  @override
  String get type => typeKey;

  @override
  ClockVariant get variant => .word;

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
