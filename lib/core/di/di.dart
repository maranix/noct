import 'package:circuitry_flutter/circuitry_flutter.dart';
import 'package:noct/core/clock/clock_service.dart';
import 'package:noct/core/storage/storage.dart';

/// Tags identifying [CircuitProvider] scopes across the App
enum CircuitScope { root }

final defaultWires = <CircuitWire>[keyValueStoreWire, clockServiceWire];

final keyValueStoreWire = Wire<KeyValueStore>(
  SharedPreferencesStore.new,
  onDispose: (store) => store.close(),
);

final clockServiceWire = Wire<ClockService>(
  DefaultClockService.new,
  onDispose: (clock) => clock.dispose(),
);
