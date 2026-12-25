/// Distances, so that screens agree with each other.
abstract final class AppSpace {
  static const double s = 8;
  static const double m = 16;
  static const double l = 24;
  static const double xl = 40;
}

abstract final class AppSizes {
  /// The smallest thing a thumb can hit reliably.
  static const double touch = 48;

  /// How wide a form or a paragraph should get on a tablet.
  static const double readable = 480;
}
