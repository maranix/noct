import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noct/core/layout/layout.dart';
import 'package:noct/core/layout/layout_renderer.dart';
import 'package:noct/core/layout/tile_registry.dart';

void main() {
  group('LayoutBounds.slice', () {
    test('slices vertically into left and right bounds', () {
      final result = LayoutBounds.full.slice(SplitDirection.vertical, 0.3);

      expect(
        result.first,
        const LayoutBounds(x: 0, y: 0, width: 0.3, height: 1),
      );
      expect(
        result.second,
        const LayoutBounds(x: 0.3, y: 0, width: 0.7, height: 1),
      );
    });

    test('slices horizontally into top and bottom bounds', () {
      const bounds = LayoutBounds(x: 0.5, y: 0, width: 0.5, height: 1);
      final result = bounds.slice(SplitDirection.horizontal, 0.4);

      expect(
        result.first,
        const LayoutBounds(x: 0.5, y: 0, width: 0.5, height: 0.4),
      );
      expect(
        result.second,
        const LayoutBounds(x: 0.5, y: 0.4, width: 0.5, height: 0.6),
      );
    });
  });

  group('LayoutBounds.resolve', () {
    test('resolves a single leaf to full bounds', () {
      const root = LayoutNode.leaf(Tile.clock);

      expect(
        LayoutBounds.resolve(root, LayoutBounds.full),
        {Tile.clock: LayoutBounds.full},
      );
    });
  });

  group('LayoutNode mutations', () {
    test('splitTile splits the targeted leaf into a SplitNode', () {
      const initial = LayoutNode.leaf(Tile.clock);
      final twoUp = initial.splitTile(
        newTile: Tile.clock,
        targetTile: Tile.clock,
        split: SplitDirection.vertical,
      );

      expect(
        twoUp,
        const LayoutNode.split(
          split: SplitDirection.vertical,
          ratio: 0.5,
          first: LayoutNode.leaf(Tile.clock),
          second: LayoutNode.leaf(Tile.clock),
        ),
      );
    });

    test('trySplitTile enforces minWidth and minHeight constraints', () {
      const tree = LayoutNode.leaf(Tile.clock);

      final valid = tree.trySplitTile(
        newTile: Tile.clock,
        targetTile: Tile.clock,
        split: SplitDirection.vertical,
        ratio: 0.5,
      );
      expect(valid, isNotNull);

      final tooNarrow = tree.trySplitTile(
        newTile: Tile.clock,
        targetTile: Tile.clock,
        split: SplitDirection.vertical,
        ratio: 0.8,
      );
      expect(tooNarrow, isNull);

      final tooShort = tree.trySplitTile(
        newTile: Tile.clock,
        targetTile: Tile.clock,
        split: SplitDirection.horizontal,
        ratio: 0.8,
      );
      expect(tooShort, isNull);
    });

    test('removeTile returns null when removing the last remaining leaf', () {
      const tree = LayoutNode.leaf(Tile.clock);
      expect(tree.removeTile(Tile.clock), isNull);
    });
  });

  group('LayoutNodeRenderer', () {
    testWidgets('positions a leaf according to resolved bounds', (
      tester,
    ) async {
      const root = LayoutNode.leaf(Tile.clock);
      final resolved = LayoutBounds.resolve(root, .full);

      await tester.pumpWidget(
        MaterialApp(
          home: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 800,
              height: 400,
              child: LayoutNodeRenderer(
                node: root,
                tileBoundsMap: resolved,
                tileChildrenMap: {
                  Tile.clock: SizedBox.expand(
                    child: Text(Tile.clock.name),
                  ),
                },
              ),
            ),
          ),
        ),
      );

      expect(
        tester.getRect(find.byKey(const ValueKey(Tile.clock))),
        const Rect.fromLTWH(0, 0, 800, 400),
      );
    });
  });
}
