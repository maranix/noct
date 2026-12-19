import 'package:material_ui/material_ui.dart';
import 'package:noct/core/clock/clock_service.dart';
import 'package:noct/features/clock/clock_settings.dart';

/// Bottom sheet for configuring a clock tile's supported options.
final class const ClockSettingsSheet({
  super.key,
  required final ClockSettings initialSettings,
  required final ValueChanged<ClockSettings> onChanged,
}) extends StatefulWidget {
  @override
  State<ClockSettingsSheet> createState() => _ClockSettingsSheetState();
}

class _ClockSettingsSheetState extends State<ClockSettingsSheet> {
  late ClockSettings _settings;

  @override
  void initState() {
    super.initState();
    _settings = widget.initialSettings;
  }

  void _updateField(String key, dynamic value) {
    final nextMap = {..._settings.toMap(), key: value};
    final next = switch (_settings) {
      DigitalClockSettings() => DigitalClockSettings.fromMap(nextMap),
      AnalogClockSettings() => AnalogClockSettings.fromMap(nextMap),
      WordClockSettings() => WordClockSettings.fromMap(nextMap),
    };
    setState(() => _settings = next);
    widget.onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          mainAxisSize: .min,
          crossAxisAlignment: .stretch,
          spacing: 8,
          children: [
            Text('Clock Settings', style: textTheme.titleLarge),
            const SizedBox(height: 4),
            _ClockSettingsBuilder(
              settingsMap: _settings.toMap(),
              onFieldChanged: _updateField,
            ),
          ],
        ),
      ),
    );
  }
}

/// Dynamically builds settings controls from a serialized [ClockSettings] map.
final class const _ClockSettingsBuilder({
  required final Map<String, dynamic> settingsMap,
  required final void Function(String key, dynamic value) onFieldChanged,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final controls = <Widget>[];
    final isStandardFormat =
        settingsMap['timeFormat'] == TimeFormat.standard.name;

    for (final entry in settingsMap.entries) {
      final control = switch (entry.key) {
        'timeFormat' => SegmentedButton<TimeFormat>(
          segments: const [
            ButtonSegment(value: .standard, label: Text('12-Hour')),
            ButtonSegment(value: .military, label: Text('24-Hour')),
          ],
          selected: {TimeFormat.values.byName(entry.value as String)},
          onSelectionChanged: (selection) => onFieldChanged(
            entry.key,
            selection.first.name,
          ),
        ),
        'showSeconds' => SwitchListTile(
          contentPadding: .zero,
          title: const Text('Show seconds'),
          value: entry.value as bool,
          onChanged: (value) => onFieldChanged(entry.key, value),
        ),
        'showAmPm' => SwitchListTile(
          contentPadding: .zero,
          title: const Text('Show AM / PM'),
          value: entry.value as bool,
          onChanged: isStandardFormat
              ? (value) => onFieldChanged(entry.key, value)
              : null,
        ),
        _ => null,
      };

      if (control != null) controls.add(control);
    }

    return Column(
      mainAxisSize: .min,
      crossAxisAlignment: .stretch,
      spacing: 8,
      children: controls,
    );
  }
}
