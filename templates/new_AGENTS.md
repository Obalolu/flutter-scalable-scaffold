# SCAFFOLD_TITLE

Rules for anyone working on this app, human or not. `test/architecture_test.dart` checks the ones marked ✓.

## Commands

```bash
flutter run --flavor dev --dart-define-from-file=env/dev.json
```

Before calling anything done:

```bash
dart format lib test && flutter analyze && flutter test
```

## Where things go

```text
lib/
  bootstrap.dart     start-up and uncaught errors
  app/               the app widget, every route, shared wiring
  core/              what features stand on: settings, network, errors, theme
  shared/widgets/    widgets that two or more features use
  features/<name>/
    domain/          what the feature is about and what it needs
    data/            where that comes from
    presentation/    screens, widgets and their state
```

- ✓ `core` and `shared` never import a feature or `app`.
- ✓ A feature never imports another feature. Move what they share to `core` or `shared`, or join them in `app`.
- ✓ `domain` has no widgets, network or storage in it.
- ✓ `presentation` never imports `data` or a network package. It asks the repository from `domain`.
- A folder exists because it has something in it. A screen with no data needs only `presentation`.

## State

// #if bloc
- Cubits hold state. States are sealed and immutable, so a `switch` covers them all.
- A cubit is made by `BlocProvider(create:)`, which also closes it. Don't register one as a singleton.
- After every `await` in a cubit, check `isClosed` before `emit`.
- Each feature registers its own repositories in `<name>_dependencies.dart`, called from `app/dependencies.dart`.
// #endif
// #if riverpod
- Notifiers hold state. Widgets watch a provider and call its notifier.
- After every `await` in a notifier, check `ref.mounted` before setting `state`.
- Each feature keeps its own providers in `<name>_providers.dart`. No other way to share objects.
- Tests replace a provider with `overrides`. Never add a way in just for tests.
// #endif

## Errors

- Repositories return `Result`. They never throw, and never let a package's own exception out.
- `Failure.message` goes on screen: plain words, and what to do next. The cause goes to `Log`.
- Every screen that loads has loading, empty, failed with a way to retry, and ready.

## Screens

- ✓ Colours come from `Theme.of(context)`. `core/theme` is the only place that names one.
- ✓ No functions that return widgets. Make a widget class.
- Distances come from `AppSpace` and `AppSizes`.
- The phone's bottom inset counts toward a gap: `SafeArea(minimum: ...)`, never inset plus gap. Check with an inset of 34 and of 0.
- Buttons that are only an icon need a `tooltip`.
- Check light and dark, a 320 wide phone and large text.

## Private things

- Nothing in `env/` is secret. It all ships in the app. Real secrets stay on a server.
- Log addresses and status codes. Never tokens, passwords, bodies or personal details.
- Use `Log`, never `print`.

## Tests

- Test what people see and what repositories promise. Swap only the data.
- A bug fix starts with a test that fails.
