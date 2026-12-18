import 'package:material_ui/material_ui.dart';
import 'package:noct/core/layout/layout.dart';
import 'package:noct/core/layout/tile_registry.dart';

final class const LayoutNodeRenderer({
  super.key,
  required final LayoutNode node,
  required final Map<Tile, LayoutBounds> tileBoundsMap,
  required final Map<Tile, Widget> tileChildrenMap,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final maxWidth = constraints.maxWidth;
        final maxHeight = constraints.maxHeight;

        final filtered = tileChildrenMap.entries
            .where((child) => tileBoundsMap.containsKey(child.key))
            .map(
              (entry) => (entry.key, entry.value, tileBoundsMap[entry.key]!),
            );

        return Stack(
          children: [
            for (final (tile, child, bounds) in filtered)
              AnimatedPositioned(
                key: ValueKey(tile),
                duration: Durations.medium2,
                top: bounds.y * maxHeight,
                left: bounds.x * maxWidth,
                height: bounds.height * maxHeight,
                width: bounds.width * maxWidth,
                child: child,
              ),
          ],
        );
      },
    );
  }
}
