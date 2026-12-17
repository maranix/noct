import 'package:circuitry_flutter/circuitry_flutter.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noct/core/clock/clock_service.dart';
import 'package:noct/features/clock/bloc/clock_cubit.dart';

final class const ClockTile({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CircuitBuilder<ClockService>(
      builder: (context, clock) => BlocProvider(
        create: (_) => ClockCubit(clock)..startTicker(),
        child: const _ClockTileRenderer(),
      ),
    );
  }
}

final class const _ClockTileRenderer() extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final textStyle = Theme.of(context).primaryTextTheme;

    return BlocBuilder<ClockCubit, DateTime>(
      builder: (context, time) => Center(
        child: Text(
          "${time.hour}:${time.minute}",
          style: textStyle.displayLarge,
        ),
      ),
    );
  }
}
