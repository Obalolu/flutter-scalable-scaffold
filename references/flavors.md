# Flavors

Each environment is its own app on the phone: `Shop dev` with the id `com.mycompany.shop.dev`, next to `Shop`.

```bash
flutter run --flavor dev --dart-define-from-file=env/dev.json
```

`--flavor` picks the native side. The file picks the settings. If they don't match, the app refuses to start, so a dev icon never talks to the live backend.

Web and desktop have no flavors here. Leave `--flavor` out.

## What was changed

- `android/app/build.gradle.kts` has a `productFlavors` block, and the manifest reads its name from it.
- `ios/Runner.xcodeproj` has a copy of Debug, Profile and Release for every flavor, and a shared scheme named after each.
- `ios/Runner/Info.plist` reads its name from `APP_DISPLAY_NAME`.

## If the command said to do it by hand

It leaves files alone when they don't look as it expects. Follow Flutter's own guides for [Android](https://docs.flutter.dev/deployment/flavors) and [iOS](https://docs.flutter.dev/deployment/flavors-ios), using the names in `env/`.

## CocoaPods

If a plugin brings a `Podfile`, tell it which configurations are debug builds, once for each flavor:

```ruby
project 'Runner', {
  'Debug' => :debug, 'Profile' => :release, 'Release' => :release,
  'Debug-dev' => :debug, 'Profile-dev' => :release, 'Release-dev' => :release,
  'Debug-prod' => :debug, 'Profile-prod' => :release, 'Release-prod' => :release,
}
```

## An icon for each

Put a different `mipmap` set in `android/app/src/dev/res/`. For iOS, add a second icon to `Assets.xcassets` and set `ASSETCATALOG_COMPILER_APPICON_NAME` for the `-dev` configurations.
