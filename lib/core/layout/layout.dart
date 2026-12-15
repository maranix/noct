import 'package:flutter/widgets.dart';

typedef SlotWidgetBuilder = Widget Function(
  BuildContext context,
  SlotSize size,
);

enum SplitEdge { top, bottom, left, right }

enum SlotShape {
  full, // ~1.0 × 1.0 (Full-screen)
  halfColumn, // ~0.5 × 1.0 (Classic Duo left/right pane)
  halfRow, // ~1.0 × 0.5 (Top/bottom stacked pane)
  quarter, // ~0.5 × 0.5 (Corner quadrant)
  strip, // Wide & short (e.g. 1.0 × 0.25 bottom clock/media bar)
}

final class const SlotSize({
  required final double widthFraction,
  required final double heightFraction,
}) {
  SlotShape get shape => switch ((widthFraction, heightFraction)) {
    (>= 0.85, >= 0.85) => .full,
    (>= 0.85, < 0.35) => .strip,
    (>= 0.85, _) => .halfRow,
    (_, >= 0.85) => .halfColumn,
    _ => .quarter,
  };
}

sealed class const LayoutNode();

final class const LayoutNodeSpecs({
  required final String id,
  required final String name,
  required final Set<SlotShape> supportedShapes,
  required final SlotWidgetBuilder builder,
});

final class const WidgetLeaf({
  required final String id,
  required final String specId,
}) extends LayoutNode;

final class const SplitNode({
  required final Axis axis,
  required final LayoutNode first,
  required final LayoutNode second,
  final double ratio = 0.5,
}) extends LayoutNode;
