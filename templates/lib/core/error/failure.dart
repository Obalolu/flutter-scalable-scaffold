/// Everything that can go wrong in a way the user should hear about.
///
/// Sealed, so a `switch` over it won't compile until every case is handled.
sealed class Failure implements Exception {
  const Failure(this.message);

  /// Safe to show on screen.
  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

final class Offline extends Failure {
  const Offline() : super('You seem to be offline. Check your connection and try again.');
}

final class TimedOut extends Failure {
  const TimedOut() : super('That took too long. Try again.');
}

final class SignedOut extends Failure {
  const SignedOut() : super('Please sign in again.');
}

/// The server understood and said no.
final class Rejected extends Failure {
  const Rejected(super.message, {this.status});

  final int? status;
}

/// A bug or an answer we can't read. [cause] is for logs, never for the screen.
final class Unexpected extends Failure {
  const Unexpected([this.cause]) : super('Something went wrong. Try again.');

  final Object? cause;
}
