/// Base exception class for MTU Chapel Timer
abstract class AppException implements Exception {
  final String message;
  final Object? cause;

  const AppException(this.message, [this.cause]);

  @override
  String toString() => '$runtimeType: $message${cause != null ? ' (Cause: $cause)' : ''}';
}

/// Thrown when an invalid timer state transition is attempted
class InvalidTimerStateTransitionException extends AppException {
  const InvalidTimerStateTransitionException(super.message);
}

/// Thrown when persistence operations fail
class StorageException extends AppException {
  const StorageException(super.message, [super.cause]);
}

/// Thrown when window communication or launch encounters an issue
class WindowException extends AppException {
  const WindowException(super.message, [super.cause]);
}

/// Thrown when event or programme validation fails
class ValidationException extends AppException {
  const ValidationException(super.message);
}
