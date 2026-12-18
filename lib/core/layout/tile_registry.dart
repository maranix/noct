/// All tiles available in Noct's layout.
enum Tile(final String title) {
  digitalClock('Digital Clock'),
  editorialClock('Editorial Clock'),
  analogClock('Analog Clock'),
  stackedClock('Stacked Clock'),
  wordClock('Word Clock'),
  day('Day'),
  date('Date');

  static const all = values;
}

abstract final class const TileRegistry() {
  static const all = Tile.all;
}
