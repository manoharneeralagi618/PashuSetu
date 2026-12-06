# PashuSetu farmer app

Flutter app for farmers: register animals, run a health check with photos, symptoms and a voice note,
see the preliminary result, ask a veterinarian, keep a health record and receive disease alerts.
English, Kannada and Hindi.

## Run (Android Studio)

1. Start the backend on port 8000 (see `../backend/README.md`).
2. Open this `mobile/` folder in Android Studio.
3. Start the `PashuSetu_Pixel` emulator and press Run.
4. Sign in as `farmer1@pashusetu.test` (password: `SEED_PASSWORD` in `backend/.env`) or create a new account.

From the emulator the app reaches the backend at `http://10.0.2.2:8000`.

## Settings

Defaults are in `lib/core/config.dart`. Override at build time:

```
flutter run --dart-define=API_URL=http://192.168.1.20:8000
flutter build apk --release --dart-define=API_URL=https://api.example.com
```

On a real phone use the PC's LAN IP (same Wi-Fi) or a deployed backend URL; `10.0.2.2` only works in the emulator.

## Structure

```
lib/
  core/       config, theme, labels and formatting helpers
  data/       models, API client, offline queue
  state/      session, farm data, check draft (Provider)
  screens/    shell + tabs (home, animals, checks, alerts, profile), check flow, case result, records
  widgets/    shared widgets
  l10n/       app_en.arb, app_kn.arb, app_hi.arb (generated localizations next to them)
```

## Commands

```
flutter pub get
flutter gen-l10n
flutter analyze
flutter test
```

## Notes

- Checks made without a connection are saved on the phone (with copies of photos and voice) and uploaded automatically when the connection returns.
- `kotlin.incremental=false` in `android/gradle.properties` avoids a Windows build error when the project and the pub cache are on different drives.
