import 'dart:math' as math;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noct/features/clock/bloc/clock_cubit.dart';
import 'package:noct/features/clock/clock_settings.dart';

/// Clean digital clock face using tabular figures and optional date/AM-PM.
final class const DigitalClockFace({
  super.key,
  required final ClockSettings settings,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final displayStyle = textTheme.displayLarge!.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    return BlocBuilder<ClockCubit, DateTime>(
      builder: (context, time) {
        final amPm = settings.formatAmPm(time);
        final date = settings.formatDate(time);

        return Padding(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: FittedBox(
              fit: .contain,
              child: Column(
                mainAxisSize: .min,
                children: [
                  Row(
                    mainAxisSize: .min,
                    crossAxisAlignment: .baseline,
                    textBaseline: .alphabetic,
                    spacing: 8,
                    children: [
                      Text(
                        settings.formatTime(time),
                        style: displayStyle.apply(fontSizeFactor: 2),
                      ),
                      if (amPm != null)
                        Text(amPm, style: textTheme.titleLarge),
                    ],
                  ),
                  if (date != null) ...[
                    const SizedBox(height: 8),
                    Text(date, style: textTheme.titleMedium),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Editorial serif clock face using Playfair Display.
final class const EditorialClockFace({
  super.key,
  required final ClockSettings settings,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final editorialStyle = textTheme.displayMedium!;

    return BlocBuilder<ClockCubit, DateTime>(
      builder: (context, time) {
        final amPm = settings.formatAmPm(time);
        final date = settings.formatDate(time);

        return Padding(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: FittedBox(
              fit: .contain,
              child: Column(
                mainAxisSize: .min,
                crossAxisAlignment: .center,
                children: [
                  if (date != null) ...[
                    Text(date.toUpperCase(), style: textTheme.labelLarge),
                    const SizedBox(height: 6),
                  ],
                  Text(
                    settings.formatTime(time),
                    style: editorialStyle.apply(fontSizeFactor: 2),
                  ),
                  if (amPm != null) ...[
                    const SizedBox(height: 4),
                    Text(amPm, style: textTheme.titleMedium),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Analog clock face with custom-painted dial and hands.
final class const AnalogClockFace({
  super.key,
  required final ClockSettings settings,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return BlocBuilder<ClockCubit, DateTime>(
      builder: (context, time) {
        final date = settings.formatDate(time);

        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: CustomPaint(
                      painter: _AnalogClockPainter(
                        time: time,
                        showSeconds: settings.showSeconds,
                        handColor: colorScheme.onSurface,
                        accentColor: colorScheme.primary,
                        tickColor: colorScheme.outlineVariant,
                      ),
                    ),
                  ),
                ),
              ),
              if (date != null) ...[
                const SizedBox(height: 8),
                Text(date, style: textTheme.titleMedium),
              ],
            ],
          ),
        );
      },
    );
  }
}

final class _AnalogClockPainter extends CustomPainter {
  const _AnalogClockPainter({
    required this.time,
    required this.showSeconds,
    required this.handColor,
    required this.accentColor,
    required this.tickColor,
  });

  final DateTime time;
  final bool showSeconds;
  final Color handColor;
  final Color accentColor;
  final Color tickColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;

    final tickPaint = Paint()
      ..color = tickColor
      ..strokeCap = .round;

    for (var i = 0; i < 12; i++) {
      final angle = (i * 30 - 90) * math.pi / 180;
      final isQuarter = i % 3 == 0;
      tickPaint.strokeWidth = isQuarter ? 3 : 1.5;
      final inner = radius * (isQuarter ? 0.82 : 0.88);
      final outer = radius * 0.96;

      canvas.drawLine(
        center + Offset(math.cos(angle) * inner, math.sin(angle) * inner),
        center + Offset(math.cos(angle) * outer, math.sin(angle) * outer),
        tickPaint,
      );
    }

    final hourAngle =
        ((time.hour % 12 + time.minute / 60) * 30 - 90) * math.pi / 180;
    final minuteAngle =
        ((time.minute + time.second / 60) * 6 - 90) * math.pi / 180;

    final hourPaint = Paint()
      ..color = handColor
      ..strokeWidth = 5
      ..strokeCap = .round;

    final minutePaint = Paint()
      ..color = handColor
      ..strokeWidth = 3
      ..strokeCap = .round;

    canvas.drawLine(
      center,
      center +
          Offset(math.cos(hourAngle), math.sin(hourAngle)) * (radius * 0.5),
      hourPaint,
    );

    canvas.drawLine(
      center,
      center +
          Offset(math.cos(minuteAngle), math.sin(minuteAngle)) * (radius * 0.74),
      minutePaint,
    );

    if (showSeconds) {
      final secondAngle = (time.second * 6 - 90) * math.pi / 180;
      final secondPaint = Paint()
        ..color = accentColor
        ..strokeWidth = 1.5
        ..strokeCap = .round;

      canvas.drawLine(
        center,
        center +
            Offset(math.cos(secondAngle), math.sin(secondAngle)) *
                (radius * 0.82),
        secondPaint,
      );
    }

    canvas.drawCircle(center, 4, Paint()..color = accentColor);
  }

  @override
  bool shouldRepaint(_AnalogClockPainter oldDelegate) =>
      oldDelegate.time != time ||
      oldDelegate.showSeconds != showSeconds ||
      oldDelegate.handColor != handColor ||
      oldDelegate.accentColor != accentColor ||
      oldDelegate.tickColor != tickColor;
}

/// Stacked bedside clock face with hours above minutes.
final class const StackedClockFace({
  super.key,
  required final ClockSettings settings,
}) extends StatelessWidget {
  static final _hour12 = DateFormat('hh');
  static final _hour24 = DateFormat('HH');
  static final _minute = DateFormat('mm');
  static final _second = DateFormat('ss');

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final digitStyle = textTheme.displayLarge!.copyWith(
      height: 0.92,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    return BlocBuilder<ClockCubit, DateTime>(
      builder: (context, time) {
        final hours = switch (settings.timeFormat) {
          .standard => _hour12.format(time),
          .military => _hour24.format(time),
        };
        final minutes = _minute.format(time);
        final amPm = settings.formatAmPm(time);
        final date = settings.formatDate(time);

        return Padding(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: FittedBox(
              fit: .contain,
              child: Column(
                mainAxisSize: .min,
                children: [
                  Text(hours, style: digitStyle.apply(fontSizeFactor: 1.8)),
                  Text(minutes, style: digitStyle.apply(fontSizeFactor: 1.8)),
                  if (settings.showSeconds || amPm != null) ...[
                    const SizedBox(height: 6),
                    Row(
                      mainAxisSize: .min,
                      spacing: 8,
                      children: [
                        if (settings.showSeconds)
                          Text(
                            ':${_second.format(time)}',
                            style: textTheme.titleLarge,
                          ),
                        if (amPm != null)
                          Text(amPm, style: textTheme.titleLarge),
                      ],
                    ),
                  ],
                  if (date != null) ...[
                    const SizedBox(height: 6),
                    Text(date, style: textTheme.titleMedium),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Minimalist word clock face expressing the time in English phrases.
final class const WordClockFace({
  super.key,
  required final ClockSettings settings,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final wordStyle = textTheme.headlineLarge!;

    return BlocBuilder<ClockCubit, DateTime>(
      builder: (context, time) {
        final phrase = formatTimeInWords(
          time,
          use24Hour: settings.timeFormat == .military,
        );
        final date = settings.formatDate(time);

        return Padding(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: FittedBox(
              fit: .contain,
              child: Column(
                mainAxisSize: .min,
                children: [
                  Text(
                    phrase,
                    textAlign: .center,
                    style: wordStyle.apply(fontSizeFactor: 1.4),
                  ),
                  if (settings.showSeconds) ...[
                    const SizedBox(height: 8),
                    Text(
                      '${time.second.toString().padLeft(2, '0')}s',
                      style: textTheme.titleMedium,
                    ),
                  ],
                  if (date != null) ...[
                    const SizedBox(height: 6),
                    Text(date, style: textTheme.titleMedium),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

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
    0 => use24Hour && (baseHour24 == 0 || baseHour24 == 12)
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
