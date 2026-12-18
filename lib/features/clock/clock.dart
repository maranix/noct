import 'dart:ui';

import 'package:circuitry_flutter/circuitry_flutter.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noct/core/clock/clock_service.dart';
import 'package:noct/core/layout/tile_controller.dart';
import 'package:noct/core/layout/tile_registry.dart';
import 'package:noct/features/clock/bloc/clock_cubit.dart';
import 'package:noct/features/clock/clock_faces.dart';
import 'package:noct/features/clock/clock_settings.dart';
import 'package:noct/features/clock/clock_settings_sheet.dart';

export 'package:noct/core/layout/tile_registry.dart' show ClockTileVariant;

const _clockDragBehavior = MaterialScrollBehavior();

/// Clock tile supporting swiping between [ClockTileVariant] faces and
/// per-tile configuration via [TileController].
final class const ClockTile({
  super.key,
  required final TileController controller,
  final ClockTileVariant initialVariant = .digital,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CircuitBuilder<ClockService>(
      builder: (context, clock) => BlocProvider(
        create: (_) => ClockCubit(clock)..startTicker(),
        child: _ClockTileRenderer(controller, initialVariant),
      ),
    );
  }
}

final class const _ClockTileRenderer(
  final TileController controller,
  final ClockTileVariant initialVariant,
) extends StatefulWidget {
  @override
  State<_ClockTileRenderer> createState() => _ClockTileRendererState();
}

class _ClockTileRendererState extends State<_ClockTileRenderer> {
  ClockSettings _settings = const ClockSettings();
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: widget.initialVariant.index);
    widget.controller.registerActionCallback('settings', _openSettings);
  }

  @override
  void dispose() {
    _pageController.dispose();
    if (!widget.controller.isDisposed) {
      widget.controller.deregisterActionCallback('settings');
    }
    super.dispose();
  }

  Future<void> _openSettings() async {
    final cubit = context.read<ClockCubit>();

    await showModalBottomSheet<void>(
      context: context,
      builder: (context) => ClockSettingsSheet(
        initialSettings: _settings,
        onChanged: (next) {
          setState(() => _settings = next);
          cubit.updateTickSchedule(next.showSeconds ? .second : .minute);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ScrollConfiguration(
    behavior: _clockDragBehavior.copyWith(
      dragDevices: const {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
      },
    ),
    child: PageView.builder(
      controller: _pageController,
      scrollDirection: .vertical,
      itemCount: ClockTileVariant.all.length,
      itemBuilder: (context, index) => switch (ClockTileVariant.all[index]) {
        .digital => DigitalClockFace(settings: _settings),
        .editorial => EditorialClockFace(settings: _settings),
        .analog => AnalogClockFace(settings: _settings),
        .stacked => StackedClockFace(settings: _settings),
        .word => WordClockFace(settings: _settings),
      },
    ),
  );
}
