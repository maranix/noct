import 'package:circuitry_flutter/circuitry_flutter.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noct/core/clock/clock_service.dart';
import 'package:noct/core/layout/tile_controller.dart';
import 'package:noct/features/date/bloc/date_cubit.dart';
import 'package:noct/features/date/date_settings.dart';
import 'package:noct/features/date/date_settings_sheet.dart';

/// Configurable date tile supporting presets and custom `intl` format
/// patterns via [DateSettings] and [TileController].
final class const DateTile({
  super.key,
  final TileController? controller,
  final DateSettings initialSettings = DateSettings.dateDefault,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CircuitBuilder<ClockService>(
      builder: (context, clock) => BlocProvider(
        create: (_) => DateCubit(clock)..start(),
        child: _DateTileRenderer(
          controller: controller,
          initialSettings: initialSettings,
        ),
      ),
    );
  }
}

final class const _DateTileRenderer({
  final TileController? controller,
  required final DateSettings initialSettings,
}) extends StatefulWidget {
  @override
  State<_DateTileRenderer> createState() => _DateTileRendererState();
}

class _DateTileRendererState extends State<_DateTileRenderer> {
  late DateSettings _settings;

  @override
  void initState() {
    super.initState();
    _settings = widget.initialSettings;
    widget.controller?.registerActionCallback('settings', _openSettings);
  }

  @override
  void dispose() {
    final controller = widget.controller;
    if (controller != null && !controller.isDisposed) {
      controller.deregisterActionCallback('settings');
    }
    super.dispose();
  }

  Future<void> _openSettings() async {
    final previewDate = context.read<DateCubit>().state;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => DateSettingsSheet(
        initialSettings: _settings,
        previewDate: previewDate,
        onChanged: (next) => setState(() => _settings = next),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isNumeric = _settings.isPrimaryNumeric;
    final primaryStyle = isNumeric
        ? textTheme.displayLarge!
              .copyWith(
                height: 0.95,
                fontFeatures: const [FontFeature.tabularFigures()],
              )
              .apply(fontSizeFactor: 2)
        : textTheme.displayMedium!.apply(fontSizeFactor: 1.5);
    final secondaryStyle = isNumeric
        ? textTheme.titleLarge
        : textTheme.labelLarge;

    return BlocBuilder<DateCubit, DateTime>(
      builder: (context, date) {
        final primary = _settings.formatPrimary(date) ?? '';
        final secondary = _settings.formatSecondary(date);

        return Padding(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: FittedBox(
              fit: .contain,
              child: Column(
                mainAxisSize: .min,
                children: [
                  if (secondary != null) Text(secondary, style: secondaryStyle),
                  Text(primary, style: primaryStyle),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
