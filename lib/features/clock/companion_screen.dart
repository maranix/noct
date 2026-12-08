import 'package:circuitry_flutter/circuitry_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noct/app/routes.dart';
import 'package:noct/features/clock/clock_controller.dart';
import 'package:noct/features/display/display_controller.dart';
import 'package:noct/features/display/display_surface.dart';

/// Full-screen ambient companion canvas driven by the NightStand grid.
///
/// Long-press or double-tap anywhere to open [AppRoutes.settings] without
/// cluttering the display with persistent UI chrome.
final class const CompanionScreen({super.key}) extends StatelessWidget {
  static void _openSettings(BuildContext context) {
    Navigator.of(context).pushNamed(AppRoutes.settings);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onLongPress: () => _openSettings(context),
        onDoubleTap: () => _openSettings(context),
        child: SafeArea(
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
      ),
    );
  }
}
