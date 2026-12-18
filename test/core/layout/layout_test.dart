import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noct/core/layout/layout.dart';
import 'package:noct/core/layout/layout_renderer.dart';
import 'package:noct/core/layout/tile_registry.dart';

void main() {
  group('LayoutBounds.slice', () {
    test('slices vertically into left and right bounds', () {
      const full = LayoutBounds.full;
      final sliced = full.slice(SplitDirection.vertical, 0.4);

      expect(sliced.first.x, closeTo(0.0, 1e-9));
      expect(sliced.first.y, closeTo(0.0, 1e-9));
      expect(sliced.first.width, closeTo(0.4, 1e-9));
      expect(sliced.first.height, closeTo(1.0, 1e-9));

      expect(sliced.second.x, closeTo(0.4, 1e-9));
      expect(sliced.second.y, closeTo(0.0, 1e-9));
      expect(sliced.second.width, closeTo(0.6, 1e-9));
      expect(sliced.second.height, closeTo(1.0, 1e-9));
    });

    test('slices horizontally into top and bottom bounds', () {
      const full = LayoutBounds.full;
      final sliced = full.slice(SplitDirection.horizontal, 0.25);

      expect(sliced.first.x, closeTo(0.0, 1e-9));
      expect(sliced.first.y, closeTo(0.0, 1e-9));
      expect(sliced.first.width, closeTo(1.0, 1e-9));
      expect(sliced.first.height, closeTo(0.25, 1e-9));

      expect(sliced.second.x, closeTo(0.0, 1e-9));
      expect(sliced.second.y, closeTo(0.25, 1e-9));
      expect(sliced.second.width, closeTo(1.0, 1e-9));
      expect(sliced.second.height, closeTo(0.75, 1e-9));
    });
  });

  group('LayoutBounds.resolve', () {
    test('resolves a single leaf to full bounds', () {
      const root = LayoutNode.leaf(Tile.digitalClock);

      expect(
        LayoutBounds.resolve(root, LayoutBounds.full),
        {Tile.digitalClock: LayoutBounds.full},
      );
    });
  });

  group('LayoutNode mutations', () {
    test('splitTile splits the targeted leaf into a SplitNode', () {
      const initial = LayoutNode.leaf(Tile.digitalClock);
      final twoUp = initial.splitTile(
        newTile: Tile.analogClock,
        targetTile: Tile.digitalClock,
        split: SplitDirection.vertical,
      );

      expect(
        twoUp,
        const LayoutNode.split(
          split: SplitDirection.vertical,
          ratio: 0.5,
          first: LayoutNode.leaf(Tile.digitalClock),
          second: LayoutNode.leaf(Tile.analogClock),
        ),
      );
    });

    test('trySplitTile enforces minWidth and minHeight constraints', () {
      const tree = LayoutNode.leaf(Tile.digitalClock);

      final valid = tree.trySplitTile(
        newTile: Tile.analogClock,
        targetTile: Tile.digitalClock,
        split: SplitDirection.vertical,
        ratio: 0.5,
      );
      expect(valid, isNotNull);

      final tooNarrow = tree.trySplitTile(
        newTile: Tile.analogClock,
        targetTile: Tile.digitalClock,
        split: SplitDirection.vertical,
        ratio: 0.8,
      );
      expect(tooNarrow, isNull);

      final tooShort = tree.trySplitTile(
        newTile: Tile.analogClock,
        targetTile: Tile.digitalClock,
        split: SplitDirection.horizontal,
        ratio: 0.8,
      );
      expect(tooShort, isNull);
    });

    test('removeTile returns null when removing the last remaining leaf', () {
      const tree = LayoutNode.leaf(Tile.digitalClock);
      expect(tree.removeTile(Tile.digitalClock), isNull);
    });
  });

  group('LayoutNodeRenderer', () {
    testWidgets('positions a leaf according to resolved bounds', (
      tester,
    ) async {
      const root = LayoutNode.leaf(Tile.digitalClock);
      final resolved = LayoutBounds.resolve(root, .full);

      await tester.pumpWidget(
        MaterialApp(
          home: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 800,
              height: 400,
              child: LayoutNodeRenderer(
                tileBoundsMap: resolved,
                tileChildrenMap: {
                  Tile.digitalClock: SizedBox.expand(
                    child: Text(Tile.digitalClock.title),
                  ),
                },
              ),
            ),
          ),
        ),
      );

      expect(
        tester.getRect(find.byKey(const ValueKey(Tile.digitalClock))),
        const Rect.fromLTWH(0, 0, 800, 400),
      );
    });
  });
}
