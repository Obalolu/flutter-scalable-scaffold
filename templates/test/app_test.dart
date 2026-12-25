// #if riverpod
import 'package:flutter_riverpod/flutter_riverpod.dart';
// #endif
import 'package:flutter_test/flutter_test.dart';
// #if bloc
import 'package:get_it/get_it.dart';
// #endif
// #if auth
import 'package:material_ui/material_ui.dart';
// #endif
import 'package:scaffold_app/app/app.dart';
import 'package:scaffold_app/bootstrap.dart';
import 'package:scaffold_app/core/config/app_env.dart';
// #if auth
// #if riverpod
import 'package:scaffold_app/features/auth/auth_providers.dart';
// #endif
import 'package:scaffold_app/features/auth/data/memory_auth_repository.dart';
// #if bloc
import 'package:scaffold_app/features/auth/domain/auth_repository.dart';
// #endif
// #endif
import 'package:scaffold_app/features/sample/data/memory_sample_repository.dart';
// #if bloc
import 'package:scaffold_app/features/sample/domain/sample_repository.dart';
// #endif
import 'package:scaffold_app/features/sample/presentation/sample_screen.dart';
// #if riverpod
import 'package:scaffold_app/features/sample/sample_providers.dart';
// #endif

void main() {
  // #if auth
  Future<void> open(WidgetTester tester, {bool signedIn = false}) async {
    final auth = MemoryAuthRepository(signedIn: signedIn);
  // #endif
  // #if !auth
  Future<void> open(WidgetTester tester) async {
  // #endif
    // #if bloc
    addTearDown(GetIt.instance.reset);
    // #if auth
    GetIt.instance.registerSingleton<AuthRepository>(auth);
    // #endif
    GetIt.instance.registerSingleton<SampleRepository>(MemorySampleRepository());
    await tester.pumpWidget(const App());
    // #endif
    // #if riverpod
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          // #if auth
          authProvider.overrideWithValue(auth),
          // #endif
          sampleRepositoryProvider.overrideWithValue(MemorySampleRepository()),
        ],
        child: const App(),
      ),
    );
    // #endif
    await tester.pumpAndSettle();
  }

  // #if auth
  testWidgets('sign in, land inside, sign out', (tester) async {
    await open(tester);
    expect(find.byType(SampleScreen), findsNothing);

    await tester.enterText(find.widgetWithText(TextFormField, 'Email'), 'ada@mail.com');
    await tester.enterText(find.widgetWithText(TextFormField, 'Password'), 'secret');
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(find.byType(SampleScreen), findsOneWidget);

    await tester.tap(find.byTooltip('Sign out'));
    await tester.pumpAndSettle();
    expect(find.byType(SampleScreen), findsNothing);
  });

  testWidgets('someone signed in goes straight in', (tester) async {
    await open(tester, signedIn: true);
    expect(find.byType(SampleScreen), findsOneWidget);
  });

  // #endif
  // #if !auth
  testWidgets('opens on the first screen', (tester) async {
    await open(tester);
    expect(find.byType(SampleScreen), findsOneWidget);
  });

  // #endif
  testWidgets('a failed start can be tried again', (tester) async {
    var tries = 0;
    await tester.pumpWidget(StartFailed(onRetry: () => tries++));
    await tester.tap(find.text('Try again'));
    expect(tries, 1);
  });

  test('refuses to start without its settings', () {
    // Tests run without env/*.json, so this is the real check.
    expect(AppEnv.check, throwsStateError);
  });
}
