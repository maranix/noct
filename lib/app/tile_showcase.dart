import 'package:material_ui/material_ui.dart';
import 'package:noct/core/layout/tile_registry.dart';

/// Sheet content listing available [Tile]s to split into the layout.
final class const TileShowcase({
  super.key,
  required final void Function(Tile) onTileTap,
}) extends StatelessWidget {
  static const _itemGap = SizedBox(height: 4);

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Column(
          mainAxisSize: .min,
          crossAxisAlignment: .stretch,
          spacing: 12,
          children: [
            Text('Add Tile', style: textTheme.titleLarge),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: Tile.all.length,
                separatorBuilder: (context, index) => _itemGap,
                itemBuilder: (context, index) {
                  final tile = Tile.all[index];

                  return ListTile(
                    leading: Icon(_iconForTile(tile)),
                    title: Text(tile.title),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    onTap: () => onTileTap(tile),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _iconForTile(Tile tile) => switch (tile) {
    .digitalClock => Icons.schedule_rounded,
    .editorialClock => Icons.menu_book_rounded,
    .analogClock => Icons.access_time_rounded,
    .stackedClock => Icons.view_agenda_rounded,
    .wordClock => Icons.text_fields_rounded,
    .day => Icons.today_rounded,
    .date => Icons.calendar_month_rounded,
  };
}
