import 'package:material_ui/material_ui.dart';
import 'package:noct/core/clock/clock_service.dart';
import 'package:noct/features/clock/clock_settings.dart';

/// Bottom sheet for configuring a clock tile's formatting and display options.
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

  void _update(ClockSettings next) {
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
            SegmentedButton<TimeFormat>(
              segments: const [
                ButtonSegment(value: .standard, label: Text('12-Hour')),
                ButtonSegment(value: .military, label: Text('24-Hour')),
              ],
              selected: {_settings.timeFormat},
              onSelectionChanged: (selection) => _update(
                _settings.copyWith(timeFormat: selection.first),
              ),
            ),
            SwitchListTile(
              contentPadding: .zero,
              title: const Text('Show seconds'),
              value: _settings.showSeconds,
              onChanged: (value) => _update(
                _settings.copyWith(showSeconds: value),
              ),
            ),
            SwitchListTile(
              contentPadding: .zero,
              title: const Text('Show date'),
              value: _settings.showDate,
              onChanged: (value) => _update(
                _settings.copyWith(showDate: value),
              ),
            ),
            SwitchListTile(
              contentPadding: .zero,
              title: const Text('Show AM / PM'),
              value: _settings.showAmPm,
              onChanged: _settings.timeFormat == .standard
                  ? (value) => _update(_settings.copyWith(showAmPm: value))
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
