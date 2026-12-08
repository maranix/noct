import 'package:material_ui/material_ui.dart';
import 'package:noct/core/theme/noct_theme.dart';
import 'package:noct/features/clock/clock_state.dart';

/// Minimal, high-legibility clock face designed for across-the-room reading.
final class const MinimalClockFace({
  super.key,
  required final ClockState state,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final period = state.periodLabel;
    final timeString = '${state.formattedHour}:${state.formattedMinute}';
    final semanticTime = period == null ? timeString : '$timeString $period';

    return Semantics(
      label: '$semanticTime, ${state.formattedDate}',
      readOnly: true,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth > 600;

          return Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isWide ? 48.0 : 24.0,
              vertical: isWide ? 32.0 : 20.0,
            ),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          timeString,
                          style: textTheme.displayLarge?.copyWith(
                            fontSize: 160,
                          ),
                        ),
                        if (period != null) ...[
                          const SizedBox(width: 14),
                          Text(
                            period,
                            style: textTheme.labelLarge?.copyWith(
                              fontSize: 28,
                              color: NoctColors.secondaryText,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      state.formattedDate,
                      style: textTheme.titleLarge?.copyWith(
                        fontSize: 28,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
