# Tutorly

A Flutter app for task and calendar management, with PDF viewing and a Firebase Realtime Database backend.

## Requirements

| Item | Version |
|------|---------|
| Flutter | 3.47.4 (stable) |
| Dart | 3.13.3 (`sdk: ^3.13.3` in `pubspec.yaml`) |
| Target platforms | **Android** and **iOS** (mobile) |

Key packages: `provider`, `http`, `table_calendar`, `flutter_pdfview`, `path_provider`, `shared_preferences`.

> `flutter_pdfview` only supports Android and iOS, so the app should be run on those platforms. 

An internet connection is required as the app utilises firebase .

## Setup

1. Install Flutter 3.47.4 or newer
2. Fetch dependencies:
   ```bash
   flutter pub get
   ```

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

# Test User Profiles
## Admin:
| Username | Password |
|------|---------|
| palmer.c@northeastern.edu | chelsea |
| woodford.t@northeastern.edu | 12345678 |

## Student
| Username | Password |
|------|---------|
| abc@northeastern.edu | abcdefg |
| middleton.j@northeastern.edu | romford |
| mapman.o@northeastern.edu | newyork |
| kelvin.k@northeastern.edu | portugal |
| abbate.l@northeastern.edu | Abbate |

