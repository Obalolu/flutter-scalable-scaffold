/// Something to tell the person running this, without a stack trace.
class Problem implements Exception {
  Problem(this.message);

  final String message;

  @override
  String toString() => message;
}
