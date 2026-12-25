/// For `TextFormField.validator`. Each returns what to tell the user, or null.
abstract final class Validators {
  static String? required(String? value) =>
      (value ?? '').trim().isEmpty ? 'This can’t be empty.' : null;

  /// Catches typos. Only a confirmation email proves an address is real.
  static String? email(String? value) =>
      RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch((value ?? '').trim())
      ? null
      : 'Enter a valid email address.';

  static String? password(String? value) =>
      (value ?? '').length < 8 ? 'Use at least 8 characters.' : null;
}
