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

## Run on the web

With Flutter and Google Chrome installed, run these commands from the project root. Flutter starts a local development server and opens the app in Chrome. See the [Flutter web setup guide](https://docs.flutter.dev/platform-integration/web/setup).

```sh
flutter pub get
flutter run -d chrome
```

On Windows, use `flutter run -d edge` to open Microsoft Edge. For another browser, run `flutter run -d web-server` and open the URL printed in the terminal.

To build a release for static hosting, run `flutter build web`. Serve the contents of `build/web/` together over HTTP. See the [Flutter web deployment guide](https://docs.flutter.dev/deployment/web).

## Run tests

```sh
flutter test
```
