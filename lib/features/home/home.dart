import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noct/app/tile_showcase.dart';
import 'package:noct/core/layout/layout.dart';
import 'package:noct/core/layout/layout_renderer.dart';
import 'package:noct/core/layout/tile_controller.dart';
import 'package:noct/core/layout/tile_registry.dart';
import 'package:noct/features/home/bloc/home_cubit.dart';

typedef TileEditCallback = void Function(Tile);

typedef TileSplitCallback = void Function(
  Tile tile,
  Tile newTile,
  SplitDirection dir,
);

typedef TileBuilder = Widget Function(
  BuildContext context,
  Tile tile,
  TileController controller,
);

final class const HomeScreen({
  super.key,
  required final TileBuilder tileBuilder,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => HomeCubit(),
    child: Scaffold(body: _HomeBody(tileBuilder)),
  );
}

final class const _HomeBody(final TileBuilder builder) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final node = context.select((HomeCubit cubit) => cubit.state.rootNode);

    final resolved = LayoutBounds.resolve(node, .full);

    return LayoutNodeRenderer(
      tileBoundsMap: resolved,
      tileChildrenMap: {
        for (final entry in resolved.entries)
          entry.key: _TileSlot(
            key: ValueKey(entry.key.name),
            tile: entry.key,
            onEdit: context.read<HomeCubit>().editTile,
            onSplit: context.read<HomeCubit>().splitTile,
            builder: builder,
          ),
      },
    );
  }
}

final class const _TileSlot({
  super.key,
  required final Tile tile,
  required final TileBuilder builder,
  final TileEditCallback? onEdit,
  final TileSplitCallback? onSplit,
}) extends StatefulWidget {
  @override
  State<_TileSlot> createState() => _TileSlotState();
}

class _TileSlotState extends State<_TileSlot> {
  static const double _splitBarSize = 40;

  late final TileController _controller;

  @override
  void initState() {
    super.initState();

    _controller = .new();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _openSplitSheet(SplitDirection dir) async {
    final splitTile = context.read<HomeCubit>().splitTile;

    final selectedTile = await showModalBottomSheet<Tile?>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => TileShowcase(
        onTileTap: Navigator.of(context).pop,
      ),
    );

    if (!mounted || selectedTile == null) return;
    splitTile(widget.tile, selectedTile, dir);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = context.select(
      (HomeCubit cubit) => cubit.state.editTile == widget.tile,
    );

    return TapRegion(
      enabled: isEditing,
      onTapOutside: (event) {
        context.read<HomeCubit>().resetEditTile();
      },
      child: Column(
        spacing: 4,
        children: [
          Expanded(
            child: Row(
              spacing: 4,
              crossAxisAlignment: .stretch,
              children: [
                Expanded(
                  child: Stack(
                    fit: .expand,
                    children: [
                      GestureDetector(
                        onTap: isEditing
                            ? context.read<HomeCubit>().resetEditTile
                            : null,
                        onLongPress: () => widget.onEdit?.call(widget.tile),
                        child: widget.builder(
                          context,
                          widget.tile,
                          _controller,
                        ),
                      ),
                      if (isEditing)
                        Positioned(
                          top: 8,
                          right: 8,
                          child: IconButton.filledTonal(
                            tooltip: '${widget.tile.name} settings',
                            onPressed: () =>
                                _controller.invokeAction('settings'),
                            icon: const Icon(Icons.settings_rounded),
                          ),
                        ),
                    ],
                  ),
                ),
                if (isEditing)
                  Padding(
                    padding: const .symmetric(
                      vertical: _splitBarSize + 4,
                      horizontal: 4,
                    ),
                    child: SizedBox(
                      width: _splitBarSize,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(padding: .zero),
                        onPressed: () => _openSplitSheet(.vertical),
                        child: const Icon(Icons.vertical_split_rounded),
                      ),
                    ),
                  ),
              ],
            ),
          ),

          if (isEditing)
            Padding(
              padding: const .symmetric(
                horizontal: _splitBarSize + 4,
                vertical: 4,
              ),
              child: SizedBox(
                width: .infinity,
                height: _splitBarSize,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(padding: .zero),
                  onPressed: () => _openSplitSheet(.horizontal),
                  child: const Icon(Icons.horizontal_split_rounded),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
