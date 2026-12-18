enum Tile(final String title) {
  clock('Clock');

  static const all = values;

  static final titles = [for (final e in values) e.title];
}

abstract final class const TileRegistry();
