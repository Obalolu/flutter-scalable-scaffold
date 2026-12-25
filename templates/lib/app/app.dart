// #if riverpod
import 'package:flutter_riverpod/flutter_riverpod.dart';
// #endif
import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
// #if riverpod
// #if auth
import '../features/auth/auth_providers.dart';
// #endif
// #endif
// #if l10n
import '../l10n/gen/app_localizations.dart';
// #endif
// #if bloc
// #if auth
import 'dependencies.dart';
// #endif
// #endif
import 'router.dart';

// #if bloc
class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  // #if auth
  late final _router = createRouter(get());
  // #endif
  // #if !auth
  late final _router = createRouter();
  // #endif
// #endif
// #if riverpod
class App extends ConsumerStatefulWidget {
  const App({super.key});

  @override
  ConsumerState<App> createState() => _AppState();
}

class _AppState extends ConsumerState<App> {
  // #if auth
  late final _router = createRouter(ref.read(authProvider));
  // #endif
  // #if !auth
  late final _router = createRouter();
  // #endif
// #endif

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    // #if l10n
    onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    // #endif
    // #if !l10n
    title: 'SCAFFOLD_TITLE',
    // #endif
    theme: AppTheme.light,
    darkTheme: AppTheme.dark,
    routerConfig: _router,
  );
}
