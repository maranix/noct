import 'package:flutter/foundation.dart';
import 'package:noct/features/display/nightstand_grid.dart';

/// Ephemeral controller for editing a [NightstandFace] draft.
///
/// Scoped to the face editor route rather than the root [Circuit].
final class FaceEditorController extends ChangeNotifier {
  FaceEditorController({NightstandFace? initialFace})
    : _face = initialFace ??
          NightstandFace.classicBedside().copyWith(
            id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
            name: 'Custom Face',
          );

  static const int minTracks = 1;
  static const int maxTracks = 4;

  NightstandFace _face;
  NightstandFace get face => _face;

  bool _editingLandscape = true;
  bool get editingLandscape => _editingLandscape;

  GridLayoutSpec get activeSpec =>
      _editingLandscape ? _face.landscape : _face.portrait;

  void setName(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty || trimmed == _face.name) return;
    _face = _face.copyWith(name: trimmed);
    notifyListeners();
  }

  void setEditingLandscape(bool value) {
    if (_editingLandscape == value) return;
    _editingLandscape = value;
    notifyListeners();
  }

  void addColumn() {
    final spec = activeSpec;
    if (spec.columns >= maxTracks) return;
    _updateSpec(
      spec.copyWith(columnFractions: [...spec.columnFractions, 25]),
    );
  }

  void removeColumn() {
    final spec = activeSpec;
    if (spec.columns <= minTracks) return;
    final nextCols = spec.columnFractions.sublist(0, spec.columns - 1);
    final nextSlots = spec.slots
        .where((s) => s.fits(nextCols.length, spec.rows))
        .toList();
    _updateSpec(
      spec.copyWith(columnFractions: nextCols, slots: nextSlots),
    );
  }

  void addRow() {
    final spec = activeSpec;
    if (spec.rows >= maxTracks) return;
    _updateSpec(
      spec.copyWith(rowFractions: [...spec.rowFractions, 25]),
    );
  }

  void removeRow() {
    final spec = activeSpec;
    if (spec.rows <= minTracks) return;
    final nextRows = spec.rowFractions.sublist(0, spec.rows - 1);
    final nextSlots = spec.slots
        .where((s) => s.fits(spec.columns, nextRows.length))
        .toList();
    _updateSpec(
      spec.copyWith(rowFractions: nextRows, slots: nextSlots),
    );
  }

  void setColumnFraction(int index, double value) {
    final spec = activeSpec;
    if (index < 0 || index >= spec.columns) return;
    final updated = [...spec.columnFractions];
    updated[index] = value.clamp(10, 100);
    _updateSpec(spec.copyWith(columnFractions: updated));
  }

  void setRowFraction(int index, double value) {
    final spec = activeSpec;
    if (index < 0 || index >= spec.rows) return;
    final updated = [...spec.rowFractions];
    updated[index] = value.clamp(10, 100);
    _updateSpec(spec.copyWith(rowFractions: updated));
  }

  GridSlot? slotAt(int col, int row) {
    for (final slot in activeSpec.slots) {
      final inCol =
          col >= slot.columnStart && col < slot.columnStart + slot.columnSpan;
      final inRow = row >= slot.rowStart && row < slot.rowStart + slot.rowSpan;
      if (inCol && inRow) return slot;
    }
    return null;
  }

  void placeWidget(GridSlot newSlot) {
    final spec = activeSpec;
    if (!newSlot.fits(spec.columns, spec.rows)) return;

    final remaining = spec.slots.where((s) => !_overlaps(s, newSlot)).toList();
    remaining.add(newSlot);
    _updateSpec(spec.copyWith(slots: remaining));
  }

  void removeSlotAt(int col, int row) {
    final target = slotAt(col, row);
    if (target == null) return;
    final remaining = activeSpec.slots.where((s) => s != target).toList();
    _updateSpec(activeSpec.copyWith(slots: remaining));
  }

  bool _overlaps(GridSlot a, GridSlot b) {
    final colsOverlap =
        a.columnStart < b.columnStart + b.columnSpan &&
        b.columnStart < a.columnStart + a.columnSpan;
    final rowsOverlap =
        a.rowStart < b.rowStart + b.rowSpan &&
        b.rowStart < a.rowStart + a.rowSpan;
    return colsOverlap && rowsOverlap;
  }

  void _updateSpec(GridLayoutSpec next) {
    _face = _editingLandscape
        ? _face.copyWith(landscape: next)
        : _face.copyWith(portrait: next);
    notifyListeners();
  }
}
