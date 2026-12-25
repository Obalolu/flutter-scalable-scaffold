# SCAFFOLD_TITLE

## Run it

```bash
flutter run --flavor dev --dart-define-from-file=env/dev.json
```

// #if remote
It starts on sample data. When your backend is ready, remove `FAKE_DATA` from `env/dev.json`.

// #endif
Each file in `env/` is one environment, installed side by side with its own name and id. Flavors are for Android and iOS. Elsewhere, leave `--flavor` out.

## Check it

```bash
flutter analyze && flutter test
```

## Add a feature

```bash
scalable_scaffold feature --feature orders
```

How the code is organised, and why, is in [AGENTS.md](AGENTS.md).
