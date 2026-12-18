import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:noct/core/annotations.dart';
import 'package:noct/core/layout/layout.dart';
import 'package:noct/core/layout/tile_registry.dart';
import 'package:noct/core/ui_state.dart';

@equatable
@CopyWith(nullable: true)
final class const HomeState({
  final UiState uiState = const .init(),
  final LayoutNode rootNode = const .leaf(ClockTileSpec.defaultRoot),
  final Tile? editTile,
}) {
  HomeState copyWith({
    UiState? uiState,
    LayoutNode? rootNode,
    Tile? Function()? editTile,
  }) => HomeState(
    uiState: uiState ?? this.uiState,
    rootNode: rootNode ?? this.rootNode,
    editTile: editTile != null ? editTile() : this.editTile,
  );

  @override
  String toString() =>
      'HomeState(uiState: $uiState, rootNode: $rootNode, editingTile: $editTile)';

  @override
  int get hashCode => Object.hash(uiState, rootNode, editTile);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is HomeState &&
        other.uiState == uiState &&
        other.rootNode == rootNode &&
        other.editTile == editTile;
  }
}

final class HomeCubit() extends Cubit<HomeState> {
  this : super(.new());

  void editTile(Tile tile) {
    if (state.editTile == tile) return;

    emit(state.copyWith(editTile: () => tile));
  }

  void resetEditTile() {
    if (state.editTile == null) return;

    emit(state.copyWith(editTile: () => null));
  }

  void splitTile(Tile tile, Tile newTile, SplitDirection dir) {
    final resolvedNode = state.rootNode.trySplitTile(
      newTile: newTile,
      targetTile: tile,
      split: dir,
    );

    // This means there isn't enough space for `newTile`
    //
    // Optionally, an error can be thrown here and intercepted
    // in the UI layer to simply display a message.
    if (resolvedNode == null) return;

    emit(state.copyWith(rootNode: resolvedNode));
  }
}
