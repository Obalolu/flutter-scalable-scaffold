import 'package:go_router/go_router.dart';

// #if auth
import '../features/auth/domain/auth_repository.dart';
import '../features/auth/presentation/sign_in_screen.dart';
import '../features/auth/presentation/sign_out_button.dart';
// #endif
import '../features/sample/presentation/sample_screen.dart';
import '../shared/widgets/message_view.dart';

/// Every address in the app, in one place.
abstract final class Routes {
  static const home = '/sample';
  // #if auth
  static const signIn = '/sign-in';
  // #endif
}

// #if auth
GoRouter createRouter(AuthRepository auth) => GoRouter(
  initialLocation: Routes.home,
  refreshListenable: auth,
  redirect: (context, state) {
    final signingIn = state.matchedLocation == Routes.signIn;
    if (!auth.isSignedIn) {
      if (signingIn) return null;
      return Uri(path: Routes.signIn, queryParameters: {'from': '${state.uri}'}).toString();
    }
    if (!signingIn) return null;
    // Back to where they were headed, as long as that's inside the app.
    final from = state.uri.queryParameters['from'] ?? '';
    return from.startsWith('/') && !from.startsWith('//') ? from : Routes.home;
  },
  routes: [
    GoRoute(path: Routes.signIn, builder: (_, _) => SignInScreen(auth: auth)),
    GoRoute(
      path: Routes.home,
      builder: (_, _) => SampleScreen(actions: [SignOutButton(auth: auth)]),
    ),
  ],
// #endif
// #if !auth
GoRouter createRouter() => GoRouter(
  initialLocation: Routes.home,
  routes: [GoRoute(path: Routes.home, builder: (_, _) => const SampleScreen())],
// #endif
  errorBuilder: (context, _) => MessagePage(
    message: 'There’s nothing here.',
    action: 'Go back to the start',
    onAction: () => context.go(Routes.home),
  ),
);
