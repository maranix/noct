import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noct/app/tile_showcase.dart';
import 'package:noct/core/layout/tile_registry.dart';

void main() {
  testWidgets('TileShowcase renders all clock variants and returns selected spec', (
    tester,
  ) async {
    Tile? tapped;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TileShowcase(
            onTileTap: (tile) => tapped = tile,
          ),
        ),
      ),
    );

    expect(find.text('Add Tile'), findsOneWidget);
    for (final variant in ClockTileVariant.all) {
      expect(find.text('Clock · ${variant.title}'), findsOneWidget);
    }

    await tester.tap(find.text('Clock · Editorial'));
    await tester.pump();

    expect(tapped, isA<ClockTileSpec>());
    final spec = tapped! as ClockTileSpec;
    expect(spec.type, TileType.clock);
    expect(spec.initialVariant, ClockTileVariant.editorial);
  });
}
