import 'package:circuitry_flutter/circuitry_flutter.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noct/core/clock/clock_service.dart';
import 'package:noct/core/layout/tile_controller.dart';
import 'package:noct/features/clock/bloc/clock_cubit.dart';
import 'package:noct/features/clock/clock_settings.dart';
import 'package:noct/features/clock/clock_settings_sheet.dart';

typedef ClockFaceBuilder<T extends ClockSettings> = Widget Function(T settings);

/// Clock tile with per-tile [ClockSettings] configured via [TileController].
final class const ClockTile<T extends ClockSettings>({
  super.key,
  required final TileController controller,
  required final T initialSettings,
  required final ClockFaceBuilder<T> faceBuilder,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CircuitBuilder<ClockService>(
      builder: (context, clock) => BlocProvider(
        create: (_) => ClockCubit(clock)..startTicker(),
        child: _ClockTileRenderer<T>(controller, initialSettings, faceBuilder),
      ),
    );
  }
}

final class const _ClockTileRenderer<T extends ClockSettings>(
  final TileController controller,
  final T initialSettings,
  final ClockFaceBuilder<T> faceBuilder,
) extends StatefulWidget {
  @override
  State<_ClockTileRenderer<T>> createState() => _ClockTileRendererState<T>();
}

class _ClockTileRendererState<T extends ClockSettings>
    extends State<_ClockTileRenderer<T>> {
  late T _settings;

  @override
  void initState() {
    super.initState();
    _settings = widget.initialSettings;
    widget.controller.registerActionCallback('settings', _openSettings);
  }

  @override
  void didUpdateWidget(covariant _ClockTileRenderer<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialSettings.runtimeType !=
        widget.initialSettings.runtimeType) {
      _settings = widget.initialSettings;
    }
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
          final updated = switch (next) {
            final T typed => typed,
            _ => null,
          };
          if (updated == null) return;

          setState(() => _settings = updated);
          cubit.updateTickSchedule(updated.showSeconds ? .second : .minute);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) => widget.faceBuilder(_settings);
}
