import 'package:material_ui/material_ui.dart';
import 'package:noct/core/layout/tile_registry.dart';

/// Sheet content showcasing available tile variants to split into the layout.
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
                itemCount: ClockTileVariant.all.length,
                separatorBuilder: (context, index) => _itemGap,
                itemBuilder: (context, index) {
                  final variant = ClockTileVariant.all[index];

                  return ListTile(
                    leading: Icon(_iconForVariant(variant)),
                    title: Text('Clock · ${variant.title}'),
                    subtitle: Text(variant.description),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    onTap: () => onTileTap(
                      ClockTileSpec(
                        id: TileRegistry.nextId(.clock),
                        initialVariant: variant,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _iconForVariant(ClockTileVariant variant) => switch (variant) {
    .digital => Icons.schedule_rounded,
    .editorial => Icons.menu_book_rounded,
    .analog => Icons.access_time_rounded,
    .stacked => Icons.view_agenda_rounded,
    .word => Icons.text_fields_rounded,
  };
}
