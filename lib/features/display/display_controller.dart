import 'dart:convert' as convert;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:noct/core/storage/storage.dart';
import 'package:noct/features/display/nightstand_grid.dart';

/// Manages the active NightStand face layout, custom faces, and orientation lock.
final class DisplayController extends ChangeNotifier {
  DisplayController(this._store) {
    _load();
  }

  final KeyValueStore _store;

  DisplayOrientation _orientation = .auto;
  DisplayOrientation get orientation => _orientation;

  NightstandFace _face = .classicBedside();
  NightstandFace get face => _face;

  List<NightstandFace> _customFaces = const [];
  List<NightstandFace> get customFaces => _customFaces;

  List<NightstandFace> get allFaces => [
    ...NightstandFace.presets,
    ..._customFaces,
  ];

  Future<void> _load() async {
    final savedOrientation = await _store.get(
      AppStorageKey.displayOrientation.key,
    );
    final savedFace = await _store.get(AppStorageKey.displayFace.key);
    final savedCustom = await _store.get(AppStorageKey.customFaces.key);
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

    if (savedCustom != null) {
      final parsedCustom = <NightstandFace>[];
      for (final raw in savedCustom) {
        final decoded = convert.json.decode(raw);
        if (decoded is Map<String, Object?>) {
          final face = NightstandFace.fromJson(decoded);
          if (face != null) parsedCustom.add(face);
        }
      }
      _customFaces = List.unmodifiable(parsedCustom);
      changed = true;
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
    await _store.set(AppStorageKey.displayOrientation.key, orientation.name);
  }

  Future<void> setFace(NightstandFace face) async {
    _face = face;
    notifyListeners();
    await _store.set(AppStorageKey.displayFace.key, face.toJson());
  }

  Future<void> saveCustomFace(
    NightstandFace face, {
    bool activate = true,
  }) async {
    final updated = [..._customFaces];
    final existingIndex = updated.indexWhere((f) => f.id == face.id);
    if (existingIndex >= 0) {
      updated[existingIndex] = face;
    } else {
      updated.add(face);
    }
    _customFaces = List.unmodifiable(updated);

    if (activate || _face.id == face.id) {
      _face = face;
      await _store.set(AppStorageKey.displayFace.key, face.toJson());
    }
    notifyListeners();
    await _persistCustomFaces();
  }

  Future<void> deleteCustomFace(String id) async {
    final updated = _customFaces.where((f) => f.id != id).toList();
    if (updated.length == _customFaces.length) return;
    _customFaces = List.unmodifiable(updated);

    if (_face.id == id) {
      _face = NightstandFace.classicBedside();
      await _store.set(AppStorageKey.displayFace.key, _face.toJson());
    }
    notifyListeners();
    await _persistCustomFaces();
  }

  Future<void> _persistCustomFaces() {
    final encoded = [
      for (final face in _customFaces) convert.json.encode(face.toJson()),
    ];
    return _store.set(AppStorageKey.customFaces.key, encoded);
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
