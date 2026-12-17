enum Tile { clock }

abstract final class const TileRegistry() {
  static const all = Tile.values;

  static const clocks = <Tile>[.clock];
}
