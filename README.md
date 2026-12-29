# Tarn

A meditation and wellness app built with Flutter. "Tarn" is a placeholder name.

## What is built

- Onboarding: Welcome and Preferences
- Accounts: create account, sign in, forgot password, sign out, delete account (Firebase Auth)
- Your goal, saved sessions, sound choices and check-ins saved per account (Cloud Firestore), or on the device for guests
- Session library with search, category chips and a filter sheet (moment, length, guide)
- Session detail
- Player with the breathing guide: lead-in, pause, hidden controls, dim, steps, three looping sounds with volume, vibration, pauses when you leave the app, reduced-motion fallback
- Check-in after a session
- Saved
- Paywall with yearly and monthly plans, restore, and failure messages (App Store and Google Play)
- Settings and the support, contact, privacy and terms pages

## Before launch

1. **Firebase.** Fill in `lib/firebase_options.dart` from the Firebase console, or run `flutterfire configure`. Turn on Email/Password sign-in, create a Firestore database, and publish `firestore.rules`. Until then the app runs in guest mode.
2. **Purchases.** Create the subscriptions `tarn_plus_yearly` and `tarn_plus_monthly` in App Store Connect and Google Play Console. Purchases are checked on the device only; add server receipt checks before real money is involved. Debug builds show an "Unlock for testing" button on the paywall.
3. **Placeholders.** Replace the bracketed text in `lib/screens/info.dart` (crisis line, support email, privacy, terms) and the name "Tarn".
4. **Voice.** Voice sessions show captions only. There are no voice recordings yet.

## Run it

```
flutter pub get
flutter run
```

Flutter 3.50.4 (stable) is the version used in the cloud build.

## Cloud build

Every push to `main` and every pull request runs `.github/workflows/build.yml` on GitHub Actions. It formats, analyzes and tests the code, then builds a debug Android APK and a web build. Download them from the run's Artifacts section.

## Layout

- `lib/theme.dart` colours and type
- `lib/data.dart` the twelve sessions
- `lib/breath.dart` the breathing maths (unit tested)
- `lib/app_state.dart` app state
- `lib/services/` accounts, storage, sound and purchases, each behind an interface so tests use stand-ins
- `lib/screens/` one file per screen
- `lib/widgets/` shared pieces
- `assets/art/` session artwork, `assets/audio/` generated sound loops, `assets/fonts/` Fraunces and Inter (SIL Open Font License)
