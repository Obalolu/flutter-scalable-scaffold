# Into an app that already exists

First: is it in Git, with nothing uncommitted? If not, ask them to commit, so this can be undone.

```bash
dart run scalable_scaffold add --dir path/to/app --feature orders --dry-run
```

Read the list with them. It never replaces a file. It says which ones it left alone, and it leaves `main.dart`, lint rules, native projects and CI to them.

Match what they have. Pass `--state` for the state library already in use. If they use Provider, ask before bringing in a second one. For a different router or a client of their own, take the pieces that help and skip the rest: two of everything is worse than either.

Then run it without `--dry-run` and join the two:

1. **Settings.** Run with `--dart-define-from-file=env/dev.json`, or have `AppEnv` read what they already use.
2. **Start-up.** In `main()`, after `WidgetsFlutterBinding.ensureInitialized()`:
   - Bloc: `await setUpDependencies();`. It resets GetIt first, so if they use GetIt already, move the registrations into their own setup and leave out the reset.
   - Riverpod: wrap the app in `ProviderScope`. With sign-in and your own API, `credentialsProvider` needs its override and `authProvider` needs `restore()` before the first screen.
   - Firebase or Supabase: start it before either, once.
3. **Routes.** If they use go_router, add the new `GoRoute` to theirs and delete `lib/app/router.dart`. If not, open the screen the way they open others.
4. **Check.** `flutter analyze`, `flutter test`, and run it. The app should do everything it did before.

Move old features over one at a time, when there's a reason to touch them. Not all at once.
