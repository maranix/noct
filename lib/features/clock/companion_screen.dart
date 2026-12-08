import 'package:circuitry_flutter/circuitry_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noct/features/clock/clock_controller.dart';
import 'package:noct/features/display/display_controller.dart';
import 'package:noct/features/display/display_surface.dart';

/// Full-screen ambient companion canvas driven by the NightStand grid.
final class const CompanionScreen({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: CircuitBuilder<DisplayController>(
          builder: (context, display) => CircuitBuilder<ClockController>(
            builder: (context, clock) => ListenableBuilder(
              listenable: Listenable.merge([display, clock]),
              builder: (context, _) => DisplaySurface(
                face: display.face,
                orientation: display.orientation,
                clockState: clock.state,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
