import 'package:circuitry_flutter/circuitry_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noct/app/routes.dart';
import 'package:noct/core/di/di.dart';
import 'package:noct/core/layout/tile_controller.dart';
import 'package:noct/core/layout/tile_registry.dart';
import 'package:noct/features/clock/clock.dart';
import 'package:noct/features/clock/clock_faces.dart';
import 'package:noct/features/clock/clock_settings.dart';
import 'package:noct/features/date/date_settings.dart';
import 'package:noct/features/date/date_tiles.dart';
import 'package:noct/features/home/home.dart';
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
          theme: _buildTheme(),
          initialRoute: AppRoutes.home,
          routes: {
            AppRoutes.home: (_) => HomeScreen(tileBuilder: _tileBuilder),
            AppRoutes.settings: (_) => const SettingsScreen(),
          },
        ),
        CircuitBuilding() => const ColoredBox(color: Colors.cyan),
        CircuitFailure(:final error) => MaterialApp(
          title: 'Noct',
          debugShowCheckedModeBanner: false,
          home: Scaffold(
            body: Center(child: Text('Failed to initialize: $error')),
          ),
        ),
      },
    );
  }

  ThemeData _buildTheme() {
    const baseTextTheme = TextTheme(
      displayLarge: TextStyle(fontFamily: 'Roboto Flex'),
      displayMedium: TextStyle(fontFamily: 'Playfair Display'),
      displaySmall: TextStyle(fontFamily: 'Playfair Display'),
      headlineLarge: TextStyle(fontFamily: 'Playfair Display'),
    );

    return ThemeData(
      fontFamily: 'Roboto Flex',
      textTheme: baseTextTheme,
    );
  }

  Widget _tileBuilder(
    BuildContext context,
    Tile tile,
    TileController controller,
  ) => switch (tile) {
    .digitalClock => ClockTile<DigitalClockSettings>(
      controller: controller,
      initialSettings: const DigitalClockSettings(),
      faceBuilder: (settings) => DigitalClockFace(settings: settings),
    ),
    .editorialClock => ClockTile<DigitalClockSettings>(
      controller: controller,
      initialSettings: const DigitalClockSettings(),
      faceBuilder: (settings) => EditorialClockFace(settings: settings),
    ),
    .analogClock => ClockTile<AnalogClockSettings>(
      controller: controller,
      initialSettings: const AnalogClockSettings(),
      faceBuilder: (settings) => AnalogClockFace(settings: settings),
    ),
    .stackedClock => ClockTile<DigitalClockSettings>(
      controller: controller,
      initialSettings: const DigitalClockSettings(),
      faceBuilder: (settings) => StackedClockFace(settings: settings),
    ),
    .wordClock => ClockTile<WordClockSettings>(
      controller: controller,
      initialSettings: const WordClockSettings(),
      faceBuilder: (settings) => WordClockFace(settings: settings),
    ),
    .day => DateTile(
      controller: controller,
      initialSettings: DateSettings.dayDefault,
    ),
    .date => DateTile(
      controller: controller,
      initialSettings: DateSettings.dateDefault,
    ),
  };
}
