import 'package:circuitry_flutter/circuitry_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noct/core/theme/noct_theme.dart';
import 'package:noct/features/clock/companion_screen.dart';

final class const NoctApp({super.key, required final List<CircuitWire> wires})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Noct',
      debugShowCheckedModeBanner: false,
      theme: NoctTheme.dark(),
      home: CircuitProvider(
        wires: wires,
        builder: (context, state) => switch (state) {
          CircuitReady() => const CompanionScreen(),
          CircuitBuilding() => const Scaffold(),
          CircuitFailure(:final error) => Scaffold(
            body: Center(child: Text('Failed to initialize: $error')),
          ),
        },
      ),
    );
  }
}
