import 'package:noct/core/storage/key_value_store.dart';

/// Centralized, type-safe storage keys for persisted Noct preferences.
enum AppStorageKey<T extends Object> {
  clockUse24Hour<bool>('clock.use24HourFormat'),
  displayOrientation<String>('display.orientation'),
  displayFace<Map<String, Object?>>('display.face');

  const AppStorageKey(this.rawKey);

  final String rawKey;

  StorageKey<T> get key => StorageKey<T>(rawKey);
}
