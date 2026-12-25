import 'dart:async';
import 'dart:ui';

// #if firebase
import 'package:firebase_core/firebase_core.dart';
// #endif
// #if crashlytics
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
// #endif
import 'package:flutter/services.dart';
// #if riverpod
import 'package:flutter_riverpod/flutter_riverpod.dart';
// #endif
import 'package:material_ui/material_ui.dart';
// #if supabase
import 'package:supabase_flutter/supabase_flutter.dart' show Supabase;
// #endif

import 'app/app.dart';
// #if bloc
import 'app/dependencies.dart';
// #endif
import 'core/config/app_env.dart';
import 'core/logging/log.dart';
// #if riverpod
// #if custom
// #if auth
import 'core/network/api_providers.dart';
// #endif
// #endif
// #if auth
import 'features/auth/auth_providers.dart';
// #endif
// #endif
import 'shared/widgets/message_view.dart';

/// Starts the app. If something it needs is missing, people see a screen that
/// says so, with a way to try again. Never a blank one.
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    Log.error('Flutter', details.exception, details.stack);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    Log.error('Uncaught', error, stack);
    return true;
  };
  await _start();
}

Future<void> _start() async {
  try {
    AppEnv.check(nativeFlavor: appFlavor);
    // #if firebase
    if (!AppEnv.fakeData) {
      await Firebase.initializeApp();
      // #if crashlytics
      Log.report = (error, stack) =>
          unawaited(FirebaseCrashlytics.instance.recordError(error, stack));
      // #endif
    }
    // #endif
    // #if supabase
    if (!AppEnv.fakeData) {
      await Supabase.initialize(url: AppEnv.supabaseUrl, publishableKey: AppEnv.supabaseKey);
    }
    // #endif
    // #if bloc
    await setUpDependencies();
    runApp(const App());
    // #endif
    // #if riverpod
    final container = ProviderContainer(
      // #if custom
      // #if auth
      overrides: [credentialsProvider.overrideWith((ref) => ref.watch(authProvider))],
      // #endif
      // #endif
    );
    // #if auth
    await container.read(authProvider).restore();
    // #endif
    runApp(UncontrolledProviderScope(container: container, child: const App()));
    // #endif
  } catch (error, stack) {
    Log.error('Could not start', error, stack);
    runApp(const StartFailed(onRetry: _start));
  }
}

class StartFailed extends StatelessWidget {
  const StartFailed({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => MaterialApp(
    home: MessagePage(message: 'The app couldn’t start.', action: 'Try again', onAction: onRetry),
  );
}
