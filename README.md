# Digimon Keywords

Digimon Keywords is an offline reference for Digimon Card Game keyword effects. Use it during a match or while building a deck to look up what a keyword does. The app filters results as you type and matches both keyword names and effect descriptions. For example, search for `Blocker` by name or `deleted` to find effects whose descriptions use that word.

The keyword data is bundled with the app in [`assets/data/keyword_effects.json`](assets/data/keyword_effects.json). The dataset is based on the Keyword Effects section of the Digimon Card Game General Rules.

## Run on Android

Use Flutter 3.50.2 with Dart 3.14.2, or a compatible newer Flutter SDK. Set up the Android SDK, then start an Android emulator or connect a phone with USB debugging enabled. Follow the [Flutter Android setup guide](https://docs.flutter.dev/platform-integration/android/setup).

From the project root, run the following commands. Replace `<device-id>` with the Android device ID shown by `flutter devices`.

```sh
flutter doctor
flutter pub get
flutter devices
flutter run -d <device-id>
```

## Build an Android APK

```sh
flutter build apk --release
```

The APK is written to `build/app/outputs/flutter-apk/app-release.apk`. Transfer it to an Android phone and open it to install **Digimon Keywords**. This project's release build uses the local debug signing key for testing.

## Run tests

```sh
flutter test
```
