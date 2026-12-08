import 'package:circuitry_flutter/circuitry_flutter.dart';
import 'package:noct/core/storage/storage.dart';
import 'package:noct/features/clock/clock_controller.dart';

final defaultWires = <CircuitWire>[
  clockControllerWire,
  keyValueStoreWire,
];

final clockControllerWire = Wire(
  ClockController.new,
  onDispose: (clock) => clock.dispose(),
);

final keyValueStoreWire = Wire<KeyValueStore>(
  SharedPrefsStore.new,
  onDispose: (store) => store.close(),
);
