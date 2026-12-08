import 'package:circuitry_flutter/circuitry_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noct/core/theme/noct_theme.dart';
import 'package:noct/features/clock/clock_controller.dart';
import 'package:noct/features/display/display_controller.dart';
import 'package:noct/features/display/nightstand_grid.dart';

/// Settings screen for clock formatting, orientation lock, and face presets.
final class const SettingsScreen({super.key}) extends StatelessWidget {
  static final List<NightstandFace> _presetFaces = [
    NightstandFace.classicBedside(),
    NightstandFace.splitDate(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: NoctColors.background,
        surfaceTintColor: Colors.transparent,
      ),
      body: CircuitBuilder<ClockController>(
        builder: (context, clock) => CircuitBuilder<DisplayController>(
          builder: (context, display) => ListenableBuilder(
            listenable: Listenable.merge([clock, display]),
            builder: (context, _) {
              return ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                children: [
                  const _SectionHeader('Clock'),
                  const SizedBox(height: 8),
                  _SettingsCard(
                    child: SwitchListTile.adaptive(
                      title: const Text('24-Hour Time'),
                      subtitle: const Text(
                        'Display hours from 00 to 23 without AM/PM',
                      ),
                      value: clock.use24HourFormat,
                      onChanged: (_) => clock.toggleTimeFormat(),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const _SectionHeader('Display'),
                  const SizedBox(height: 8),
                  _SettingsCard(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Orientation Lock',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: SegmentedButton<DisplayOrientation>(
                              segments: const [
                                ButtonSegment(
                                  value: .auto,
                                  label: Text('Auto'),
                                ),
                                ButtonSegment(
                                  value: .portrait,
                                  label: Text('Portrait'),
                                ),
                                ButtonSegment(
                                  value: .landscape,
                                  label: Text('Landscape'),
                                ),
                              ],
                              selected: {display.orientation},
                              onSelectionChanged: (selection) {
                                display.setOrientation(selection.first);
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const _SectionHeader('NightStand Face'),
                  const SizedBox(height: 8),
                  _SettingsCard(
                    child: RadioGroup<String>(
                      groupValue: display.face.id,
                      onChanged: (id) {
                        if (id == null) return;
                        final selected = _presetFaces.firstWhere(
                          (f) => f.id == id,
                        );
                        display.setFace(selected);
                      },
                      child: Column(
                        children: [
                          for (var i = 0; i < _presetFaces.length; i++) ...[
                            if (i > 0)
                              Divider(
                                height: 1,
                                color: NoctColors.mutedText.withValues(
                                  alpha: 0.25,
                                ),
                              ),
                            RadioListTile<String>(
                              title: Text(_presetFaces[i].name),
                              subtitle: Text(
                                '${_presetFaces[i].landscape.columns}x${_presetFaces[i].landscape.rows} landscape • '
                                '${_presetFaces[i].portrait.columns}x${_presetFaces[i].portrait.rows} portrait',
                              ),
                              value: _presetFaces[i].id,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

final class const _SectionHeader(final String title) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Text(
        title.toUpperCase(),
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: NoctColors.secondaryText,
          letterSpacing: 1.4,
        ),
      ),
    );
  }
}

final class const _SettingsCard({required final Widget child})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: NoctColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: child,
      ),
    );
  }
}
