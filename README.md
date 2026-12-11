# Sudoku

A polished Sudoku game for Flutter, built on the `dev_core` package (theme, localization, storage, routing, DI).

## Run

```
flutter pub get
flutter analyze
flutter test
flutter run
```

Pure-Dart checks of the engine and game logic (no device needed):

```
dart run tool/engine_check.dart 60
dart run tool/session_check.dart
dart run tool/models_check.dart
```

## Structure

- `lib/core` — shared Core (do not edit; update it with its own scripts).
- `lib/features/game/domain` — engine, session, settings, stats (no Flutter imports).
- `lib/features/game/data` — persistence on the Core key-value store.
- `lib/features/game/presentation` — controller, feedback (sound/haptics), board and widgets, game screen.
- `lib/features/home`, `lib/features/stats` — menu and statistics.
- `lib/shared` — palette, design, strings (en/ar), small widgets.
- `assets/sounds`, `assets/music` — generated sound effects and the ambient music loop (`tool/generate_audio.py`).
- `assets/fonts` — Poppins and IBM Plex Sans Arabic (SIL Open Font License).
- `tool/generate_brand.py` — regenerates the app icon and splash images for every platform from the in-app logo.

See `PROJECT_PROGRESS.md` for status, decisions and open items.
