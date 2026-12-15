import 'package:circuitry_flutter/circuitry_flutter.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noct/core/clock/clock_service.dart';
import 'package:noct/features/widgets/clock/bloc/clock_bloc.dart';

final class const DefaultClockFace({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CircuitBuilder<ClockService>(
      builder: (context, clock) => BlocProvider(
        create: (_) => ClockCubit(clock),
        child: const _ClockUI(),
      ),
    );
  }
}

final class const _ClockUI() extends StatefulWidget {
  @override
  State<_ClockUI> createState() => __ClockUIState();
}

class __ClockUIState extends State<_ClockUI> {
  @override
  Widget build(BuildContext context) => GestureDetector(
    child: BlocBuilder<ClockCubit, DateTime>(
      builder: (context, time) => Text("${time.hour}:${time.minute}"),
    ),
  );
}
