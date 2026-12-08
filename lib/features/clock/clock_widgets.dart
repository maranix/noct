import 'package:material_ui/material_ui.dart';
import 'package:noct/core/theme/noct_theme.dart';
import 'package:noct/features/clock/clock_state.dart';

/// Displays `HH:MM` scaled to fill its grid cell.
final class const ClockTimeWidget({super.key, required final ClockState state})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final time = '${state.formattedHour}:${state.formattedMinute}';

    return Semantics(
      label: time,
      readOnly: true,
      child: Center(
        child: FittedBox(
          fit: BoxFit.contain,
          child: Text(
            time,
            style: textTheme.displayLarge?.copyWith(fontSize: 200),
          ),
        ),
      ),
    );
  }
}

/// Displays `AM` / `PM` in 12-hour mode (empty in 24-hour mode).
final class const ClockPeriodWidget({super.key, required final ClockState state})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final period = state.periodLabel;
    if (period == null) return const SizedBox.shrink();

    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          period,
          style: textTheme.labelLarge?.copyWith(
            fontSize: 40,
            color: NoctColors.secondaryText,
          ),
        ),
      ),
    );
  }
}

/// Displays the full concise date (`Tue, Dec 8`).
final class const ClockDateWidget({super.key, required final ClockState state})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          state.formattedDate,
          style: textTheme.titleLarge?.copyWith(fontSize: 48),
        ),
      ),
    );
  }
}

/// Displays the abbreviated month (`Dec`).
final class const ClockMonthWidget({super.key, required final ClockState state})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: FittedBox(
        fit: BoxFit.contain,
        child: Text(
          state.formattedMonth.toUpperCase(),
          style: textTheme.titleLarge?.copyWith(
            fontSize: 72,
            letterSpacing: 3.0,
          ),
        ),
      ),
    );
  }
}

/// Displays the day of month (`8`).
final class const ClockDayWidget({super.key, required final ClockState state})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: FittedBox(
        fit: BoxFit.contain,
        child: Text(
          state.formattedDay,
          style: textTheme.displayLarge?.copyWith(fontSize: 160),
        ),
      ),
    );
  }
}

/// Displays the abbreviated weekday (`Tue`).
final class const ClockWeekdayWidget({super.key, required final ClockState state})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: FittedBox(
        fit: BoxFit.contain,
        child: Text(
          state.formattedWeekday.toUpperCase(),
          style: textTheme.titleLarge?.copyWith(fontSize: 64),
        ),
      ),
    );
  }
}

/// Displays the four-digit year (`2026`).
final class const ClockYearWidget({super.key, required final ClockState state})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: FittedBox(
        fit: BoxFit.contain,
        child: Text(
          state.formattedYear,
          style: textTheme.titleLarge?.copyWith(fontSize: 64),
        ),
      ),
    );
  }
}

/// Subtle horizontal divider for separating stacked cells.
final class const DividerSlotWidget({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        height: 1,
        color: NoctColors.mutedText.withValues(alpha: 0.4),
      ),
    );
  }
}
