import 'package:circuitry_flutter/circuitry_flutter.dart';
import 'package:noct/core/storage/storage.dart';
import 'package:noct/features/clock/clock_controller.dart';
import 'package:noct/features/display/display_controller.dart';

/// Tags identifying [CircuitProvider] scopes across the widget tree.
enum CircuitScope {
  root,
  faceEditor,
}

final defaultWires = <CircuitWire>[
  clockControllerWire,
  keyValueStoreWire,
  displayControllerWire,
];

final clockControllerWire = Wire.takes<KeyValueStore>().to(
  ClockController.new,
  onDispose: (clock) => clock.dispose(),
);

final keyValueStoreWire = Wire<KeyValueStore>(
  SharedPrefsStore.new,
  onDispose: (store) => store.close(),
);

final displayControllerWire = Wire.takes<KeyValueStore>().to(
  DisplayController.new,
  onDispose: (display) => display.dispose(),
);
