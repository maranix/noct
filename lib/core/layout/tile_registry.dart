/// Typed, namespaced identifier for a tile category.
extension type const TileType._(String id) {
  static const clock = TileType._('noct.clock');

  static const all = [clock];
}

/// Visual face variants supported by [ClockTileSpec].
enum ClockTileVariant {
  digital('Digital', 'Clean tabular digits'),
  editorial('Editorial', 'Serif display typography'),
  analog('Analog', 'Classic dial with hands'),
  stacked('Stacked', 'Bold vertical bedside hours'),
  word('Word', 'Time written in words');

  const ClockTileVariant(this.title, this.description);

  final String title;
  final String description;

  static const all = values;
}

/// Concrete tile instance placed in a [LayoutNode] leaf.
sealed class Tile {
  const Tile({required this.id, required this.type});

  final String id;
  final TileType type;

  @override
  int get hashCode => id.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is Tile && other.id == id);
}

/// Clock tile instance with an optional starting [ClockTileVariant].
final class ClockTileSpec extends Tile {
  const ClockTileSpec({
    required super.id,
    this.initialVariant = .digital,
  }) : super(type: TileType.clock);

  static const defaultRoot = ClockTileSpec(id: 'noct.clock#root');

  final ClockTileVariant initialVariant;
}

abstract final class const TileRegistry() {
  static int _nextInstance = 0;

  static const all = TileType.all;

  /// Generates a unique instance ID for a newly created tile.
  static String nextId(TileType type) => '${type.id}#${_nextInstance++}';
}
