import 'package:circuitry_flutter/circuitry_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noct/features/clock/clock_controller.dart';
import 'package:noct/features/clock/minimal_clock_face.dart';

/// Full-screen ambient companion canvas displaying the active clock widget.
final class const CompanionScreen({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: CircuitBuilder<ClockController>(
          builder: (context, clock) => ListenableBuilder(
            listenable: clock,
            builder: (context, _) => MinimalClockFace(state: clock.state),
          ),
        ),
      ),
    );
  }
}
