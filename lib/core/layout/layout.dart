import 'package:noct/core/annotations.dart';

enum SplitDirection { vertical, horizontal }

typedef LayoutConstraints = ({int maxTiles, double minWidth, double minHeight});

const LayoutConstraints _defaultLayoutConstraints = (
  maxTiles: 4,
  minWidth: 0.25,
  minHeight: 0.25,
);

@equatable
@copyWith
final class const LayoutBounds({
  required final double x,
  required final double y,
  required final double width,
  required final double height,
}) {
  static const full = LayoutBounds(x: 0, y: 0, width: 1, height: 1);

  static Map<String, LayoutBounds> resolve(
    LayoutNode node,
    LayoutBounds bounds,
  ) => switch (node) {
    _LeafNode(:final tileId) => {tileId: bounds},
    _SplitNode(:final ratio, :final split, :final first, :final second) => () {
      final slice = bounds.slice(split, ratio);

      // TODO: Optimization Path
      //
      // Right now it creates a brand new map on each recursing depth
      // then merges maps as it unwinds from the call stack.
      //
      // Alternate suggestion:
      //
      // Create a helper function where a map reference is passed to the
      // recursing function and it populates/adds resolved node directly.
      //
      // We will avoid O(N) map allocations and O(N) merge as well.
      return <String, LayoutBounds>{}
        ..addAll(resolve(first, slice.first))
        ..addAll(resolve(second, slice.second));
    }(),
  };

  ({LayoutBounds first, LayoutBounds second}) slice(
    SplitDirection split,
    double ratio,
  ) {
    if (split == .vertical) {
      final firstWidth = width * ratio;
      final secondWidth = width - firstWidth;

      return (
        first: copyWith(width: firstWidth),
        second: copyWith(x: x + firstWidth, width: secondWidth),
      );
    } else {
      final firstHeight = height * ratio;
      final secondHeight = height - firstHeight;

      return (
        first: copyWith(height: firstHeight),
        second: copyWith(y: y + firstHeight, height: secondHeight),
      );
    }
  }

  @override
  int get hashCode => Object.hash(x, y, width, height);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is LayoutBounds &&
        other.x == x &&
        other.y == y &&
        other.width == width &&
        other.height == height;
  }

  @override
  String toString() =>
      'LayoutBounds(x: $x, y: $y, width: $width, height: $height)';

  LayoutBounds copyWith({
    double? x,
    double? y,
    double? width,
    double? height,
  }) => LayoutBounds(
    x: x ?? this.x,
    y: y ?? this.y,
    width: width ?? this.width,
    height: height ?? this.height,
  );
}

sealed class const LayoutNode() {
  const factory leaf(String tileId) = _LeafNode;

  const factory split({
    required SplitDirection split,
    required double ratio,
    required LayoutNode first,
    required LayoutNode second,
  }) = _SplitNode;

  LayoutNode? trySplitTile({
    required String newTileId,
    required String targetTileId,
    required SplitDirection split,
    double ratio = 0.5,
    LayoutConstraints constraints = _defaultLayoutConstraints,
  }) {
    final node = splitTile(
      newTileId: newTileId,
      targetTileId: targetTileId,
      split: split,
      ratio: ratio,
    );

    final resolved = LayoutBounds.resolve(node, LayoutBounds.full);

    // Check if we have exceeded the maxTiles limit
    if (resolved.length <= constraints.maxTiles) {
      if (constraints.validateBoundsAll(resolved.values)) {
        // Return if adding this node doesn't cause our BSP layout to exceed the
        // `maxTiles`, `minWidth` and `minHeight` constraints
        return node;
      }
    }

    return null;
  }

  LayoutNode? removeTile(String targetTileId) => switch (this) {
    _LeafNode(:final tileId) when tileId == targetTileId => null,
    _LeafNode() => this,
    _SplitNode(:final split, :final ratio, :final first, :final second) => () {
      final f = first.removeTile(targetTileId);
      final s = second.removeTile(targetTileId);

      if (f == null) return s;
      if (s == null) return f;

      return LayoutNode.split(split: split, ratio: ratio, first: f, second: s);
    }(),
  };

  LayoutNode splitTile({
    required String newTileId,
    required String targetTileId,
    required SplitDirection split,
    double ratio = 0.5,
  }) => switch (this) {
    _LeafNode(:final tileId) when tileId == targetTileId => .split(
      split: split,
      ratio: ratio,
      first: this,
      second: .leaf(newTileId),
    ),
    _LeafNode() => this,
    _SplitNode(
      split: final nodeSplit,
      ratio: final nodeRatio,
      :final first,
      :final second,
    ) =>
      .split(
        split: nodeSplit,
        ratio: nodeRatio,
        first: first.splitTile(
          newTileId: newTileId,
          targetTileId: targetTileId,
          split: split,
          ratio: ratio,
        ),
        second: second.splitTile(
          newTileId: newTileId,
          targetTileId: targetTileId,
          split: split,
          ratio: ratio,
        ),
      ),
  };
}

@equatable
final class const _LeafNode(final String tileId) extends LayoutNode {
  @override
  String toString() => 'LeafNode(tileId: $tileId)';

  @override
  int get hashCode => tileId.hashCode;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is _LeafNode && other.tileId == tileId;
  }
}

@equatable
final class const _SplitNode({
  required final double ratio,
  required final SplitDirection split,
  required final LayoutNode first,
  required final LayoutNode second,
}) extends LayoutNode {
  this : assert(ratio > 0 && ratio < 1);

  @override
  String toString() =>
      'SplitNode(split: $split, ratio: $ratio, first: $first, second: $second)';

  @override
  int get hashCode => Object.hash(split, ratio, first, second);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is _SplitNode &&
        other.split == split &&
        other.ratio == ratio &&
        other.first == first &&
        other.second == second;
  }
}

extension _LayoutContraintsValidation on LayoutConstraints {
  /// Validates each `LayoutBounds`'s `width` and `height` satisfies `minWidth` and `minHeight` requirements
  bool validateBoundsAll(Iterable<LayoutBounds> bounds) => bounds.every(
    (b) => b.width >= minWidth && b.height >= minHeight,
  );
}
