import 'package:circuitry_flutter/circuitry_flutter.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noct/core/clock/clock_service.dart';
import 'package:noct/core/layout/tile_controller.dart';
import 'package:noct/features/clock/bloc/clock_cubit.dart';

enum ClockTileVariant {
  digital;

  static const all = values;
}

final class const ClockTile({
  super.key,
  required final TileController controller,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CircuitBuilder<ClockService>(
      builder: (context, clock) => BlocProvider(
        create: (_) => ClockCubit(clock)..startTicker(),
        child: _ClockTileRenderer(controller),
      ),
    );
  }
}

final class const _ClockTileRenderer(final TileController controller)
    extends StatefulWidget {
  @override
  State<_ClockTileRenderer> createState() => _ClockTileRendererState();
}

class _ClockTileRendererState extends State<_ClockTileRenderer> {
  void _onVariantChange(int index) {
    widget.controller.registerActionCallback('settings', () {
      showModalBottomSheet(
        context: context,
        builder: (context) => switch (index) {
          _ => Text("Settings"),
        },
      );
    });
  }

  @override
  void initState() {
    super.initState();

    _onVariantChange(0);
  }

  @override
  Widget build(BuildContext context) => PageView.builder(
    scrollDirection: .vertical,
    itemCount: ClockTileVariant.all.length,
    onPageChanged: _onVariantChange,
    itemBuilder: (context, index) => switch (ClockTileVariant.all[index]) {
      .digital => const _DigitalClockFace(),
    },
  );
}

final class const _DigitalClockFace() extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final textStyle = Theme.of(context).primaryTextTheme;

    final displayText = textStyle.displayLarge!;

    return BlocBuilder<ClockCubit, DateTime>(
      builder: (context, time) => Center(
        child: FittedBox(
          child: Text(
            "${time.hour}:${time.minute}",
            style: displayText.apply(fontSizeFactor: 2),
          ),
        ),
      ),
    );
  }
}
