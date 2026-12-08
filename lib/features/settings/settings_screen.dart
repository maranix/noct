import 'package:circuitry_flutter/circuitry_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noct/app/routes.dart';
import 'package:noct/core/theme/noct_theme.dart';
import 'package:noct/features/clock/clock_controller.dart';
import 'package:noct/features/display/display_controller.dart';
import 'package:noct/features/display/nightstand_grid.dart';

/// Settings screen for clock formatting, orientation lock, and face presets.
final class const SettingsScreen({super.key}) extends StatelessWidget {
  static void _openFaceEditor(
    BuildContext context, [
    NightstandFace? initialFace,
  ]) {
    Navigator.of(context).pushNamed(
      AppRoutes.faceEditor,
      arguments: initialFace,
    );
  }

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
              final allFaces = display.allFaces;
              final customIds = {
                for (final f in display.customFaces) f.id,
              };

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
                        final selected = allFaces.firstWhere((f) => f.id == id);
                        display.setFace(selected);
                      },
                      child: Column(
                        children: [
                          for (var i = 0; i < allFaces.length; i++) ...[
                            if (i > 0)
                              Divider(
                                height: 1,
                                color: NoctColors.mutedText.withValues(
                                  alpha: 0.25,
                                ),
                              ),
                            RadioListTile<String>(
                              title: Text(allFaces[i].name),
                              subtitle: Text(
                                '${allFaces[i].landscape.columns}x${allFaces[i].landscape.rows} landscape • '
                                '${allFaces[i].portrait.columns}x${allFaces[i].portrait.rows} portrait',
                              ),
                              value: allFaces[i].id,
                              secondary: customIds.contains(allFaces[i].id)
                                  ? Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                          tooltip: 'Edit Face',
                                          icon: const Icon(
                                            Icons.edit_outlined,
                                            size: 20,
                                          ),
                                          onPressed: () => _openFaceEditor(
                                            context,
                                            allFaces[i],
                                          ),
                                        ),
                                        IconButton(
                                          tooltip: 'Delete Face',
                                          icon: const Icon(
                                            Icons.delete_outline,
                                            size: 20,
                                          ),
                                          onPressed: () => display
                                              .deleteCustomFace(allFaces[i].id),
                                        ),
                                      ],
                                    )
                                  : null,
                            ),
                          ],
                          Divider(
                            height: 1,
                            color: NoctColors.mutedText.withValues(alpha: 0.25),
                          ),
                          ListTile(
                            leading: const Icon(Icons.add),
                            title: const Text('Create Custom Face'),
                            onTap: () => _openFaceEditor(context),
                          ),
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
    return Material(
      color: NoctColors.surface,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}
