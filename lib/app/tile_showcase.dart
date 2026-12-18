import 'package:material_ui/material_ui.dart';
import 'package:noct/core/layout/tile_registry.dart';

final class const TileShowcase({
  super.key,
  required final void Function(Tile) onTileTap,
}) extends StatelessWidget {
  static const _itemGap = SizedBox(height: 4);

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      itemCount: Tile.all.length,
      separatorBuilder: (context, index) => _itemGap,
      itemBuilder: (context, index) {
        final title = Tile.titles[index];

        return Text(title);
      },
    );
  }
}
