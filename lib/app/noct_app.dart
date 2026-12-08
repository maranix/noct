import 'package:circuitry_flutter/circuitry_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noct/app/routes.dart';
import 'package:noct/core/di/di.dart';
import 'package:noct/core/theme/noct_theme.dart';
import 'package:noct/features/clock/companion_screen.dart';
import 'package:noct/features/display/nightstand_grid.dart';
import 'package:noct/features/face_editor/face_editor_screen.dart';
import 'package:noct/features/settings/settings_screen.dart';

/// Root application widget for Noct.
final class const NoctApp({super.key, required final List<CircuitWire> wires})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CircuitProvider(
      tag: CircuitScope.root,
      wires: wires,
      builder: (context, state) => switch (state) {
        CircuitReady() => MaterialApp(
          title: 'Noct',
          debugShowCheckedModeBanner: false,
          theme: NoctTheme.dark(),
          initialRoute: AppRoutes.companion,
          routes: {
            AppRoutes.companion: (_) => const CompanionScreen(),
            AppRoutes.settings: (_) => const SettingsScreen(),
          },
          onGenerateRoute: (routeSettings) {
            if (routeSettings.name == AppRoutes.faceEditor) {
              final initialFace = routeSettings.arguments as NightstandFace?;
              return MaterialPageRoute<void>(
                settings: routeSettings,
                builder: (_) => FaceEditorScreen(initialFace: initialFace),
              );
            }
            return null;
          },
        ),
        CircuitBuilding() => const ColoredBox(color: NoctColors.background),
        CircuitFailure(:final error) => MaterialApp(
          title: 'Noct',
          debugShowCheckedModeBanner: false,
          theme: NoctTheme.dark(),
          home: Scaffold(
            body: Center(child: Text('Failed to initialize: $error')),
          ),
        ),
      },
    );
  }
}
