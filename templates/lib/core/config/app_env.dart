/// Settings that differ between environments. They come from `env/*.json`:
///
///     flutter run --flavor dev --dart-define-from-file=env/dev.json
///
/// Everything here ships inside the app, where anyone can read it. Keep real
/// secrets on a server.
abstract final class AppEnv {
  static const name = String.fromEnvironment('APP_ENV');
  static const isProd = name == 'prod';
  // #if remote
  /// Sample data and a sign-in that accepts anyone. For building screens before
  /// the backend is ready. Never allowed in prod.
  static const fakeData = bool.fromEnvironment('FAKE_DATA');
  // #endif
  // #if custom
  static const apiUrl = String.fromEnvironment('API_URL');
  // #endif
  // #if supabase
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabaseKey = String.fromEnvironment('SUPABASE_KEY');
  // #endif

  /// Stops at launch with a useful message, not on the first request.
  static void check({String? nativeFlavor}) {
    if (name.isEmpty) {
      throw StateError('No settings. Run with --dart-define-from-file=env/dev.json');
    }
    // A dev icon talking to the live backend is an expensive surprise.
    if (nativeFlavor != null && nativeFlavor != name) {
      throw StateError('Flavor "$nativeFlavor" was built with env/$name.json.');
    }
    // #if remote
    if (isProd && fakeData) {
      throw StateError('Remove FAKE_DATA from env/prod.json.');
    }
    if (fakeData) return;
    // #endif
    const missing = <String>[
      // #if custom
      if (apiUrl == '') 'API_URL',
      // #endif
      // #if supabase
      if (supabaseUrl == '') 'SUPABASE_URL',
      if (supabaseKey == '') 'SUPABASE_KEY',
      // #endif
    ];
    if (missing.isNotEmpty) {
      throw StateError('env/$name.json needs ${missing.join(', ')}.');
    }
  }
}
