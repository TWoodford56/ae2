# ae2

A Flutter app for task and calendar management, with PDF viewing and a Firebase Realtime Database backend (accessed over REST with email/password authentication).

## Requirements

| Item | Version |
|------|---------|
| Flutter | 3.47.4 (stable) |
| Dart | 3.13.3 (`sdk: ^3.13.3` in `pubspec.yaml`) |
| Target platforms | **Android** and **iOS** (mobile) |

Key packages: `provider`, `http`, `table_calendar`, `flutter_pdfview`, `path_provider`, `shared_preferences`.

> `flutter_pdfview` only supports Android and iOS, so the app should be run on those platforms. The desktop/web folders are Flutter scaffolding and are not supported targets.

An internet connection is required (the app talks to Firebase).

## Setup

1. Install Flutter 3.47.4 or newer: https://docs.flutter.dev/get-started/install
2. Check your environment and fix anything flagged:
   ```bash
   flutter doctor
   ```
3. Fetch dependencies:
   ```bash
   flutter pub get
   ```

### Platform tooling

- **Android:** Android Studio with the Android SDK, command-line tools, and accepted licences (`flutter doctor --android-licenses`).
- **iOS:** macOS with Xcode and CocoaPods (iOS cannot be built on Windows/Linux).

## Running the app

List available devices and emulators:

```bash
flutter devices
flutter emulators
```

### On an emulator / simulator

**Android emulator**
1. Create an AVD in Android Studio (Device Manager), or run `flutter emulators`.
2. Launch it:
   ```bash
   flutter emulators --launch <emulator_id>
   ```
3. Run the app:
   ```bash
   flutter run
   ```

**iOS simulator (macOS only)**
```bash
open -a Simulator
flutter run
```

### On a physical device

**Android**
1. On the phone, enable *Developer options* (tap *Build number* 7 times) and turn on *USB debugging*.
2. Connect via USB and accept the debugging prompt on the phone.
3. Confirm it appears in `flutter devices`, then:
   ```bash
   flutter run -d <device_id>
   ```

**iOS (macOS only)**
1. Connect the iPhone and trust the computer; enable *Developer Mode* (Settings → Privacy & Security).
2. Open `ios/Runner.xcworkspace` in Xcode, select the *Runner* target → *Signing & Capabilities*, and choose your development team.
3. Run:
   ```bash
   flutter run -d <device_id>
   ```

### Release build

```bash
flutter run --release            # on a connected device
flutter build apk                # Android APK
flutter build ios                # iOS (macOS only)
```

## Tests

```bash
flutter test
```

## Troubleshooting

- Device not listed: run `flutter doctor -v` and re-check USB debugging / trust prompts.
- Build issues after changing dependencies: `flutter clean && flutter pub get`.
