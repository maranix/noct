import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noct/app/tile_showcase.dart';
import 'package:noct/core/layout/tile_registry.dart';

void main() {
  testWidgets('TileShowcase renders tiles and invokes onTileTap', (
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
    expect(find.text('Clock'), findsOneWidget);

    await tester.tap(find.text('Clock'));
    await tester.pump();

    expect(tapped, Tile.clock);
  });
}
