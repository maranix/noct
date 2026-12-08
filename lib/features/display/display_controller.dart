import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:noct/core/storage/storage.dart';
import 'package:noct/features/display/nightstand_grid.dart';

/// Manages the active NightStand face layout and display orientation lock.
final class DisplayController extends ChangeNotifier {
  DisplayController(this._store) {
    _load();
  }

  static const StorageKey<String> _orientationKey = .new('display.orientation');
  static const StorageKey<Map<String, Object?>> _faceKey = .new('display.face');

  final KeyValueStore _store;

  DisplayOrientation _orientation = .auto;
  DisplayOrientation get orientation => _orientation;

  NightstandFace _face = .classicBedside();
  NightstandFace get face => _face;

  Future<void> _load() async {
    final savedOrientation = await _store.get(_orientationKey);
    final savedFace = await _store.get(_faceKey);
    var changed = false;

    if (savedOrientation != null) {
      final parsed = DisplayOrientation.values
          .where((o) => o.name == savedOrientation)
          .firstOrNull;
      if (parsed != null && parsed != _orientation) {
        _orientation = parsed;
        await _applySystemOrientation(parsed);
        changed = true;
      }
    }

    if (savedFace != null) {
      final parsed = NightstandFace.fromJson(savedFace);
      if (parsed != null) {
        _face = parsed;
        changed = true;
      }
    }

    if (changed) {
      notifyListeners();
    }
  }

  Future<void> setOrientation(DisplayOrientation orientation) async {
    if (_orientation == orientation) return;
    _orientation = orientation;
    notifyListeners();
    await _applySystemOrientation(orientation);
    await _store.set(_orientationKey, orientation.name);
  }

  Future<void> setFace(NightstandFace face) async {
    _face = face;
    notifyListeners();
    await _store.set(_faceKey, face.toJson());
  }

  Future<void> _applySystemOrientation(DisplayOrientation orientation) {
    final preferred = switch (orientation) {
      .auto => const <DeviceOrientation>[],
      .portrait => const [
          DeviceOrientation.portraitUp,
          DeviceOrientation.portraitDown,
        ],
      .landscape => const [
          DeviceOrientation.landscapeLeft,
          DeviceOrientation.landscapeRight,
        ],
    };
    return SystemChrome.setPreferredOrientations(preferred);
  }
}
