# Tarn

A meditation and wellness app built with Flutter. "Tarn" is a placeholder name.

## What is built so far

- Onboarding: Welcome and Preferences
- Session library with search, category chips and a length filter
- Session detail
- Player with the breathing guide (lead-in, pause, hidden controls, pauses when you leave the app, reduced-motion fallback)
- Check-in after a session
- Saved
- Bottom bar: Sessions, Breathe, Saved

## Not built yet

- Sound and voice audio
- Paywall and purchases (locked sessions show a notice)
- Filter sheet, settings and support screens
- Saving your choices between app launches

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
- `lib/screens/` one file per screen
- `lib/widgets/` shared pieces
- `assets/art/` session artwork, `assets/fonts/` Fraunces and Inter (SIL Open Font License)
