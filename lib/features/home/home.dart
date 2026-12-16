import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noct/core/layout/layout.dart';
import 'package:noct/core/layout/layout_renderer.dart';
import 'package:noct/features/faces/clock/widgets/default_clock_face.dart';
import 'package:noct/features/home/bloc/home_cubit.dart';

final class const HomeScreen({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => HomeCubit(),
    child: const _HomeBody(),
  );
}

final class const _HomeBody() extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<HomeCubit, HomeState>(
          builder: (context, state) => LayoutCanvas(
            node: state.rootNode,
          ),
        ),
      ),
    );
  }
}

final class const LayoutCanvas({super.key, required final LayoutNode node})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return LayoutNodeRenderer(
      node: node,
      builder: (context, tileId, bounds) => switch (tileId) {
        'clock' => const DefaultClockFace(),
        _ => const SizedBox.shrink(),
      },
    );
  }
}
