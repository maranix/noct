import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noct/core/layout/layout.dart';
import 'package:noct/core/layout/layout_renderer.dart';
import 'package:noct/core/layout/tile_registry.dart';
import 'package:noct/features/home/bloc/home_cubit.dart';

typedef TileEditCallback = void Function(Tile);
typedef TileSplitCallback = void Function(
  Tile tile,
  Tile newTile,
  SplitDirection dir,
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

    return LayoutNodeRenderer(
      node: node,
      builder: (context, tile, bounds) => _TileSlot(
        key: ValueKey(tile.name),
        tile: tile,
        onEdit: context.read<HomeCubit>().editTile,
        onSplit: context.read<HomeCubit>().splitTile,
        child: builder(context, tile, bounds),
      ),
    );
  }
}

final class const _TileSlot({
  super.key,
  required final Tile tile,
  required final Widget child,
  final TileEditCallback? onEdit,
  final TileSplitCallback? onSplit,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isEditing = context.select(
      (HomeCubit cubit) => cubit.state.editTile == tile,
    );

    return TapRegion(
      enabled: isEditing,
      onTapOutside: (event) {
        context.read<HomeCubit>().resetEditTile();
      },
      child: GestureDetector(
        onLongPress: () => onEdit?.call(tile),
        child: child,
      ),
    );
  }
}
