import 'package:noct/core/annotations.dart';

sealed class const UiState() {
  const factory init() = UiStateInit;

  const factory loading() = UiStateLoading;

  const factory success() = UiStateSuccess;

  const factory error(
    String message, [
    Object? error,
    StackTrace? stackTrace,
  ]) = UiStateError;

  bool get isInit => this is UiStateInit;

  bool get isError => this is UiStateError;

  bool get isLoading => this is UiStateLoading;

  bool get isSuccess => this is UiStateSuccess;
}

@equatable
final class const UiStateInit() extends UiState;

@equatable
final class const UiStateLoading() extends UiState;

@equatable
final class const UiStateSuccess() extends UiState;

@equatable
final class const UiStateError(
  final String message, [
  Object? error,
  StackTrace? stackTrace,
]) extends UiState {
  @override
  String toString() => 'UiStateError(message: $message)';

  @override
  int get hashCode => message.hashCode;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UiStateError && other.message == message;
  }
}
