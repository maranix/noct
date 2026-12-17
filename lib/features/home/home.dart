import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noct/core/layout/layout_renderer.dart';
import 'package:noct/features/home/bloc/home_cubit.dart';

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

    return LayoutNodeRenderer(node: node, builder: builder);
  }
}
