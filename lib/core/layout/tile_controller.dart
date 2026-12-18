import 'dart:async';

typedef TileActionCallback = FutureOr<void> Function();

final class TileController() {
  final _actionMap = <String, TileActionCallback>{};

  bool _disposed = false;

  bool get isDisposed => _disposed;

  /// Executes [action] if a [TileActionCallback] was previously registered
  /// otherwise it is a no-op.
  ///
  /// **It is callers responsibility for handling any error cases or thrown
  /// exceptions**.
  FutureOr<void> invokeAction(String action) {
    if (_disposed) {
      throw StateError(
        "Cannot invoke $action action from a disposed TileController.",
      );
    }

    final cb = _actionMap[action];
    if (cb == null) return null;

    return cb();
  }

  void registerActionCallback(
    String action,
    TileActionCallback callback,
  ) {
    if (_disposed) {
      throw StateError(
        "Cannot register $action action in a disposed TileController",
      );
    }

    _actionMap[action] = callback;
  }

  void deregisterActionCallback(String action) {
    if (_disposed) {
      throw StateError(
        "Cannot deregister $action action in a disposed TileController",
      );
    }

    _actionMap.remove(action);
  }

  void dispose() {
    if (_disposed) {
      throw StateError("Cannot dispose an already disposed TileController");
    }

    _actionMap.clear();
    _disposed = true;
  }
}

