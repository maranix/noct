import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noct/core/layout/layout.dart';
import 'package:noct/core/layout/layout_renderer.dart';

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
      const root = LayoutNode.leaf('clock');

      expect(
        LayoutBounds.resolve(root, LayoutBounds.full),
        {'clock': LayoutBounds.full},
      );
    });

    test('resolves nested splits accurately', () {
      const root = LayoutNode.split(
        split: SplitDirection.vertical,
        ratio: 0.5,
        first: LayoutNode.leaf('clock'),
        second: LayoutNode.split(
          split: SplitDirection.horizontal,
          ratio: 0.5,
          first: LayoutNode.leaf('weather'),
          second: LayoutNode.leaf('media'),
        ),
      );

      final resolved = LayoutBounds.resolve(root, LayoutBounds.full);

      expect(resolved, {
        'clock': const LayoutBounds(x: 0, y: 0, width: 0.5, height: 1),
        'weather': const LayoutBounds(x: 0.5, y: 0, width: 0.5, height: 0.5),
        'media': const LayoutBounds(x: 0.5, y: 0.5, width: 0.5, height: 0.5),
      });
    });
  });

  group('LayoutNode mutations', () {
    test('splitTile splits the targeted leaf and leaves siblings untouched', () {
      const initial = LayoutNode.leaf('clock');
      final twoUp = initial.splitTile(
        newTileId: 'weather',
        targetTileId: 'clock',
        split: SplitDirection.vertical,
      );
      final threeUp = twoUp.splitTile(
        newTileId: 'media',
        targetTileId: 'weather',
        split: SplitDirection.horizontal,
        ratio: 0.4,
      );

      expect(
        threeUp,
        const LayoutNode.split(
          split: SplitDirection.vertical,
          ratio: 0.5,
          first: LayoutNode.leaf('clock'),
          second: LayoutNode.split(
            split: SplitDirection.horizontal,
            ratio: 0.4,
            first: LayoutNode.leaf('weather'),
            second: LayoutNode.leaf('media'),
          ),
        ),
      );
    });

    test('trySplitTile enforces maxTiles constraint', () {
      LayoutNode? tree = const LayoutNode.leaf('t1');
      tree = tree.trySplitTile(
        newTileId: 't2',
        targetTileId: 't1',
        split: SplitDirection.vertical,
      );
      tree = tree!.trySplitTile(
        newTileId: 't3',
        targetTileId: 't1',
        split: SplitDirection.horizontal,
      );
      tree = tree!.trySplitTile(
        newTileId: 't4',
        targetTileId: 't2',
        split: SplitDirection.horizontal,
      );
      expect(tree, isNotNull);

      final fifth = tree!.trySplitTile(
        newTileId: 't5',
        targetTileId: 't1',
        split: SplitDirection.vertical,
      );
      expect(fifth, isNull);
    });

    test('trySplitTile enforces minWidth and minHeight constraints', () {
      const tree = LayoutNode.leaf('t1');

      final tooNarrow = tree.trySplitTile(
        newTileId: 't2',
        targetTileId: 't1',
        split: SplitDirection.vertical,
        ratio: 0.2,
      );
      expect(tooNarrow, isNull);

      final tooShort = tree.trySplitTile(
        newTileId: 't2',
        targetTileId: 't1',
        split: SplitDirection.horizontal,
        ratio: 0.8,
      );
      expect(tooShort, isNull);
    });

    test('removeTile collapses parent split and promotes sibling', () {
      const tree = LayoutNode.split(
        split: SplitDirection.vertical,
        ratio: 0.5,
        first: LayoutNode.leaf('clock'),
        second: LayoutNode.split(
          split: SplitDirection.horizontal,
          ratio: 0.5,
          first: LayoutNode.leaf('weather'),
          second: LayoutNode.leaf('media'),
        ),
      );

      final afterRemove = tree.removeTile('weather');
      expect(
        afterRemove,
        const LayoutNode.split(
          split: SplitDirection.vertical,
          ratio: 0.5,
          first: LayoutNode.leaf('clock'),
          second: LayoutNode.leaf('media'),
        ),
      );
    });

    test('removeTile returns null when removing the last remaining leaf', () {
      const tree = LayoutNode.leaf('clock');
      expect(tree.removeTile('clock'), isNull);
    });
  });

  group('LayoutNodeRenderer', () {
    testWidgets('positions each leaf according to resolved bounds', (
      tester,
    ) async {
      const root = LayoutNode.split(
        split: SplitDirection.vertical,
        ratio: 0.25,
        first: LayoutNode.leaf('clock'),
        second: LayoutNode.split(
          split: SplitDirection.horizontal,
          ratio: 0.5,
          first: LayoutNode.leaf('weather'),
          second: LayoutNode.leaf('media'),
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 800,
              height: 400,
              child: LayoutNodeRenderer(
                root: root,
                builder: (_, tileId, _) => SizedBox.expand(
                  child: Text(tileId),
                ),
              ),
            ),
          ),
        ),
      );

      expect(
        tester.getRect(find.byKey(const ValueKey('clock'))),
        const Rect.fromLTWH(0, 0, 200, 400),
      );
      expect(
        tester.getRect(find.byKey(const ValueKey('weather'))),
        const Rect.fromLTWH(200, 0, 600, 200),
      );
      expect(
        tester.getRect(find.byKey(const ValueKey('media'))),
        const Rect.fromLTWH(200, 200, 600, 200),
      );
    });
  });
}
