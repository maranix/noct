import 'package:material_ui/material_ui.dart';
import 'package:noct/core/layout/layout.dart';
import 'package:noct/core/layout/tile_registry.dart';

typedef TileBuilder = Widget Function(
  BuildContext context,
  Tile tile,
  LayoutBounds bounds,
);

final class const LayoutNodeRenderer({
  super.key,
  required final LayoutNode node,
  required final TileBuilder builder,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final maxWidth = constraints.maxWidth;
        final maxHeight = constraints.maxHeight;

        final node = LayoutBounds.resolve(this.node, .full);

        return Stack(
          children: [
            for (final entry in node.entries)
              AnimatedPositioned(
                key: ValueKey(entry.key),
                duration: Durations.medium2,
                top: entry.value.y * maxHeight,
                left: entry.value.x * maxWidth,
                height: entry.value.height * maxHeight,
                width: entry.value.width * maxWidth,
                child: builder(context, entry.key, entry.value),
              ),
          ],
        );
      },
    );
  }
}
