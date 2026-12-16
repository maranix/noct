import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:noct/core/annotations.dart';
import 'package:noct/core/layout/layout.dart';
import 'package:noct/core/ui_state.dart';

@equatable
@copyWith
final class const HomeState({
  final UiState uiState = const .init(),
  final LayoutNode rootNode = const .leaf('clock'),
}) {
  HomeState copyWith({
    UiState? uiState,
    LayoutNode? rootNode,
  }) => HomeState(
    uiState: uiState ?? this.uiState,
    rootNode: rootNode ?? this.rootNode,
  );

  @override
  String toString() => 'HomeState(uiState: $uiState, rootNode: $rootNode)';

  @override
  int get hashCode => Object.hash(uiState, rootNode);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is HomeState &&
        other.uiState == uiState &&
        other.rootNode == rootNode;
  }
}

final class HomeCubit() extends Cubit<HomeState> {
  this : super(.new());
}
