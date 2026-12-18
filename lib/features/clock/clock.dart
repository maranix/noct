import 'package:circuitry_flutter/circuitry_flutter.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noct/core/clock/clock_service.dart';
import 'package:noct/core/layout/tile_controller.dart';
import 'package:noct/features/clock/bloc/clock_cubit.dart';
import 'package:noct/features/clock/clock_settings.dart';
import 'package:noct/features/clock/clock_settings_sheet.dart';

typedef ClockFaceBuilder = Widget Function(ClockSettings settings);

/// Clock tile with per-tile [ClockSettings] configured via [TileController].
final class const ClockTile({
  super.key,
  required final TileController controller,
  required final ClockFaceBuilder faceBuilder,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CircuitBuilder<ClockService>(
      builder: (context, clock) => BlocProvider(
        create: (_) => ClockCubit(clock)..startTicker(),
        child: _ClockTileRenderer(controller, faceBuilder),
      ),
    );
  }
}

final class const _ClockTileRenderer(
  final TileController controller,
  final ClockFaceBuilder faceBuilder,
) extends StatefulWidget {
  @override
  State<_ClockTileRenderer> createState() => _ClockTileRendererState();
}

class _ClockTileRendererState extends State<_ClockTileRenderer> {
  ClockSettings _settings = const ClockSettings();

  @override
  void initState() {
    super.initState();
    widget.controller.registerActionCallback('settings', _openSettings);
  }

  @override
  void dispose() {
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
  Widget build(BuildContext context) => widget.faceBuilder(_settings);
}
