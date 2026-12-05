/// Failure types — plain Dart, no dependencies.
///
/// Repositories / services return (or throw) these instead of raw strings
/// so the UI can show a consistent, user-friendly [message].
///
/// NOTE: lib/data/services/firebase_service.dart still defines its own
/// local Failure classes for its internal helpers — this file is the
/// shared core version for the rest of the app.

abstract class Failure {
  final String message;

  const Failure(this.message);

  @override
  String toString() => message;
}

/// The server / backend returned an error.
class ServerFailure extends Failure {
  const ServerFailure([
    String message = 'Something went wrong on the server. Please try again.',
  ]) : super(message);
}

/// Authentication failed (wrong credentials, expired session, …).
class AuthFailure extends Failure {
  const AuthFailure([
    String message = 'Authentication failed. Please sign in again.',
  ]) : super(message);
}

/// No internet connection / request could not reach the server.
class NetworkFailure extends Failure {
  const NetworkFailure([String message = 'No internet connection.'])
    : super(message);
}

/// User input failed validation.
class ValidationFailure extends Failure {
  const ValidationFailure([
    String message = 'Please check your input and try again.',
  ]) : super(message);
}

/// The requested document / resource does not exist.
class NotFoundFailure extends Failure {
  const NotFoundFailure([String message = 'The requested item was not found.'])
    : super(message);
}

/// Reading from or writing to the local cache failed.
class CacheFailure extends Failure {
  const CacheFailure([String message = 'Could not load saved data.'])
    : super(message);
}

/// Anything that does not fit the categories above.
class UnknownFailure extends Failure {
  const UnknownFailure([
    String message = 'Something went wrong. Please try again.',
  ]) : super(message);
}
