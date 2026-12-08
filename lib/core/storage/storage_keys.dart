import 'package:noct/core/storage/key_value_store.dart';

/// Centralized, type-safe storage keys (`location.component.configuration`).
enum AppStorageKey<T extends Object>(final String _rawKey) {
  clockUse24Hour<bool>('settings.clock.use24HourFormat'),
  displayOrientation<String>('settings.display.orientation'),
  displayFace<Map<String, Object?>>('settings.nightstand.face'),
  customFaces<List<String>>('settings.nightstand.customFaces');

  StorageKey<T> get key => StorageKey<T>(_rawKey);
}
