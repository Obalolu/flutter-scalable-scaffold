# Things to add when they're needed

Not in the command, because most apps need only some and each comes with a decision. Check the package's own page for the current version and setup. Put each one in `core/` behind a small class, so features don't know which package it is.

| Need | Look at first | Watch out for |
| --- | --- | --- |
| Remember a setting | `shared_preferences` | Never for tokens |
| Work offline | `drift` for related data, or Firestore's own cache | Decide what wins when both sides changed, before writing code |
| Push notifications | `firebase_messaging` with `flutter_local_notifications` | Ask for permission when it makes sense to the person, not at launch. A separate Firebase project for each environment |
| Google and Apple sign-in | `google_sign_in`, `sign_in_with_apple` | Add a method to `AuthRepository` for each |
| Subscriptions | `purchases_flutter` | Digital goods generally have to use the stores' own billing |
| Crash reports | `--firebase crashlytics`, or `sentry_flutter` | Set `Log.report` in `bootstrap.dart` |
| Analytics | `posthog_flutter`, `firebase_analytics` | Ask first where the law says so. No personal details in events |
| Pictures from the web | `cached_network_image` | Give each a size |
| Icon and splash | `flutter_launcher_icons`, `flutter_native_splash` | One settings file for each flavor |
| Many models with many fields | `freezed`, `json_serializable` | Adds a build step. For a few models, plain classes are quicker |

## Languages

`context`-based text comes from `AppLocalizations.of(context)`. The files are in `lib/l10n/`, and only the app's name is in them so far. For each sentence in a screen: add a key to every `.arb` file, run `flutter gen-l10n`, and use it. For failures, switch over the sealed `Failure` in a widget instead of showing `message`.

Flutter's own buttons and date pickers don't come in every language. Yoruba, Igbo, Hausa and Pidgin are missing, for example. For those, add a delegate that loads the English Material and Cupertino texts, or the app will fail when that language is chosen.

## Before a release

- **Signing.** New Android projects sign releases with the debug key. Make an upload key and read it from `android/key.properties`, which must stay out of Git. Keep a copy somewhere safe.
- **Settings.** `env/prod.json` is filled in and has no `FAKE_DATA`.
- **Build.** `flutter build appbundle --flavor prod --dart-define-from-file=env/prod.json --obfuscate --split-debug-info=build/symbols`. Keep the symbols, or crash reports can't be read.
- **A real phone.** Install the release build and sign in, lose the connection, come back, sign out.
