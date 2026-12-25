import 'package:material_ui/material_ui.dart';

import 'app_tokens.dart';

/// The only file with colours in it. Change [seed] and the whole palette follows, light and dark.
abstract final class AppTheme {
  static const seed = Color(0xFF2F5D50);

  static final light = _build(Brightness.light);
  static final dark = _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final colors = ColorScheme.fromSeed(seedColor: seed, brightness: brightness);
    return ThemeData(
      colorScheme: colors,
      // To use your own typeface, add it to pubspec.yaml and name it here:
      // fontFamily: 'Your Font',
      inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder()),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(minimumSize: const Size(64, AppSizes.touch)),
      ),
      snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    );
  }
}
