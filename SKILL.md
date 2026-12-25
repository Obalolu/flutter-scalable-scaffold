---
name: flutter-scalable-scaffold
description: Set up a new Flutter app, or add structure to an existing one, with choices that fit it. Asks about the backend, sign-in, state (Bloc or Riverpod), environments and languages, then runs a tested command that builds it. Use when someone wants to start a Flutter project, scaffold one, or add a feature to an app made with this.
---

# Flutter scalable scaffold

You ask, decide and explain. The command writes the code. Don't write by hand what it can generate: every combination it makes has been analyzed and tested, and a retyped version hasn't.

## 1. Look before asking

- Run `flutter --version`. If it fails, stop and help install Flutter.
- Is there a `pubspec.yaml` here? Then they may want **add** or **feature**, not a new app. Read it, `lib/` and any `AGENTS.md` first.
- Has the person already said what the app does, or what the backend is? Don't ask again.

## 2. Ask

Use [references/questions.md](references/questions.md). It has the questions, what each answer changes, and what to recommend. Ask in two or three groups, not one at a time. Always give your recommendation with one reason.

Then say back, in a few lines, what you'll build and why. Get a yes before creating anything.

## 3. Build

From this skill's folder:

```bash
dart pub get
```

```bash
dart run scalable_scaffold create --name my_app --org com.mycompany --dir ~/projects --backend custom --auth custom --state bloc
```

- `--help` lists every option. `--dry-run` shows what would be written.
- For an app that already exists, use `add` and follow [references/existing-app.md](references/existing-app.md).
- For one more feature, use `feature --dir path/to/app --feature orders`.

It creates the app, adds the newest packages that fit the installed Flutter, sets up native flavors, then runs the analyzer and tests. If a step fails, read its output and fix the cause. Don't pass `--no-check` to get past a failure.

## 4. Fit it to them

The app now runs on sample data with one plain list screen. Make it theirs, in this order:

1. The model and repository in `lib/features/<name>/`: rename `title` to real fields and update both the fake and the real repository.
2. The error and sign-in shapes, if their API differs from the comments in `api_client.dart` and `api_auth_repository.dart`.
3. `seed` in `lib/core/theme/app_theme.dart`, and their typeface.
4. Anything they asked for that isn't in the command: [references/extras.md](references/extras.md).

Backend setup is in [references/backends.md](references/backends.md), native flavors in [references/flavors.md](references/flavors.md).

## 5. Check, then hand over

- `flutter analyze` and `flutter test` pass in the app.
- It builds: `flutter build apk --debug --flavor dev --dart-define-from-file=env/dev.json`, and for iOS `flutter build ios --simulator --debug` with the same two options.
- Tell them the command to run it, what's still fake, and what only they can do, such as making a Firebase project. Say what you didn't check.

Follow the app's own `AGENTS.md` from here on.
