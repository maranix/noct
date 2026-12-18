import 'package:circuitry_flutter/circuitry_flutter.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noct/core/clock/clock_service.dart';
import 'package:noct/features/clock/bloc/clock_cubit.dart';

/// Displays the current day of the week (e.g. "Friday").
final class const DayTile({super.key}) extends StatelessWidget {
  static final _dayFormat = DateFormat('EEEE');
  static final _shortDayFormat = DateFormat('EEE');

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return CircuitBuilder<ClockService>(
      builder: (context, clock) => BlocProvider(
        create: (_) => ClockCubit(clock)..startTicker(),
        child: BlocBuilder<ClockCubit, DateTime>(
          builder: (context, time) => Padding(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: FittedBox(
                fit: .contain,
                child: Column(
                  mainAxisSize: .min,
                  children: [
                    Text(
                      _shortDayFormat.format(time).toUpperCase(),
                      style: textTheme.labelLarge,
                    ),
                    Text(
                      _dayFormat.format(time),
                      style: textTheme.displayMedium!.apply(fontSizeFactor: 1.5),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Displays the current month and day of month (e.g. "DEC 18").
final class const DateTile({super.key}) extends StatelessWidget {
  static final _monthFormat = DateFormat('MMMM');
  static final _dayNumberFormat = DateFormat('d');

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return CircuitBuilder<ClockService>(
      builder: (context, clock) => BlocProvider(
        create: (_) => ClockCubit(clock)..startTicker(),
        child: BlocBuilder<ClockCubit, DateTime>(
          builder: (context, time) => Padding(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: FittedBox(
                fit: .contain,
                child: Column(
                  mainAxisSize: .min,
                  children: [
                    Text(
                      _monthFormat.format(time).toUpperCase(),
                      style: textTheme.titleLarge,
                    ),
                    Text(
                      _dayNumberFormat.format(time),
                      style: textTheme.displayLarge!.copyWith(
                        height: 0.95,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ).apply(fontSizeFactor: 2),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
