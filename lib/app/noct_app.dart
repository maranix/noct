import 'package:circuitry_flutter/circuitry_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noct/app/routes.dart';
import 'package:noct/core/theme/noct_theme.dart';
import 'package:noct/features/clock/companion_screen.dart';
import 'package:noct/features/settings/settings_screen.dart';

/// Root application widget for Noct.
final class const NoctApp({super.key, required final List<CircuitWire> wires})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CircuitProvider(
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
        ),
        CircuitBuilding() => MaterialApp(
          title: 'Noct',
          debugShowCheckedModeBanner: false,
          theme: NoctTheme.dark(),
          home: const Scaffold(),
        ),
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
