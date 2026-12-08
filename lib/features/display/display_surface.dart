import 'package:flutter_layout_grid/flutter_layout_grid.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noct/features/clock/clock_state.dart';
import 'package:noct/features/clock/clock_widgets.dart';
import 'package:noct/features/display/nightstand_grid.dart';

/// Renders a [NightstandFace] onto the full display surface using [LayoutGrid].
final class const DisplaySurface({
  super.key,
  required final NightstandFace face,
  required final DisplayOrientation orientation,
  required final ClockState clockState,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isLandscape = switch (orientation) {
          .landscape => true,
          .portrait => false,
          .auto => constraints.maxWidth >= constraints.maxHeight,
        };

        final spec = isLandscape ? face.landscape : face.portrait;
        final horizontalPadding = isLandscape ? 48.0 : 24.0;
        final verticalPadding = isLandscape ? 32.0 : 24.0;

        return Padding(
          padding: EdgeInsets.symmetric(
            horizontal: horizontalPadding,
            vertical: verticalPadding,
          ),
          child: LayoutGrid(
            columnSizes: [for (final f in spec.columnFractions) f.fr],
            rowSizes: [for (final f in spec.rowFractions) f.fr],
            columnGap: spec.columnGap,
            rowGap: spec.rowGap,
            children: [
              for (final slot in spec.slots)
                _buildSlotWidget(slot.widgetType, clockState).withGridPlacement(
                  columnStart: slot.columnStart,
                  columnSpan: slot.columnSpan,
                  rowStart: slot.rowStart,
                  rowSpan: slot.rowSpan,
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSlotWidget(NightstandWidgetType type, ClockState state) {
    return switch (type) {
      .clockTime => ClockTimeWidget(state: state),
      .clockPeriod => ClockPeriodWidget(state: state),
      .clockDate => ClockDateWidget(state: state),
      .clockMonth => ClockMonthWidget(state: state),
      .clockDay => ClockDayWidget(state: state),
      .clockWeekday => ClockWeekdayWidget(state: state),
      .clockYear => ClockYearWidget(state: state),
      .divider => const DividerSlotWidget(),
    };
  }
}
