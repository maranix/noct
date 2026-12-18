import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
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
    child: _HomeBody(tileBuilder),
  );
}

final class const _HomeBody(final TileBuilder builder) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final node = context.select((HomeCubit cubit) => cubit.state.rootNode);

    final resolved = LayoutBounds.resolve(node, .full);

    return LayoutNodeRenderer(
      node: node,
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
      child: GestureDetector(
        onLongPress: () => widget.onEdit?.call(widget.tile),
        child: widget.builder(context, widget.tile, _controller),
      ),
    );
  }
}
