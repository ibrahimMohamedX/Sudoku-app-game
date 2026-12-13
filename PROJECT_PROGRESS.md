# Sudoku — Project Progress

Last updated: 2026-12-09 (second iteration)

## Honest status

| Area | State | How it was verified |
|---|---|---|
| Engine (solver, logic solver, generator, grading) | Done, unchanged | `dart run tool/engine_check.dart 40` passed: every puzzle unique and consistent; graded as requested 100% (hard ~92-95%) |
| Game session (input, locking, notes, undo/redo, mistakes, hints, save format) | Done | `dart run tool/session_check.dart` passed (now includes locking, lock-aware undo, hint de-duplication, exact loss at the limit, unlimited mode) |
| Settings / stats / daily models | Done | `dart run tool/models_check.dart` passed (audio settings clamp, round trip, old saves) |
| `GameController` + `GameRepository` (stats, hearts, win/loss, replay, resume, persistence, settings) | Done | The real controller and repository code were executed under a minimal stub of `flutter` / `core` (outside the project, not shipped): 60+ assertions passed, see "Verified scenarios" |
| Flutter UI (board, screens, settings, theme, audio playback) | Written, NOT compiled | Only syntax (`dart format`), import resolution, translation-key coverage and `verify_feature.py` (0 errors). `flutter analyze`, `flutter test` and a real run were NOT possible (no Flutter SDK here) |
| Audio assets | Generated and measured | Peaks, RMS, clipping, DC offset and music loudness measured (see below). Nothing was listened to on a speaker |
| Icons and native splash | Generated; Android/iOS/desktop/web files written | Source images rendered and visually checked in a preview sheet. Native XML/storyboard/plist edits were NOT built or run on any device |
| `test/` (flutter_test: engine, session, models, repository, controller flow, widgets) | Written, NOT run | Equivalent logic is covered by the `tool/` checks and the stub run above |

## What changed in this iteration

1. App icon and splash
   - The in-app logo mark (rounded gradient square with the 3x3 tile pattern) is the app icon everywhere. `tool/generate_brand.py` regenerates all of it.
   - Android: legacy launcher PNGs (mdpi-xxxhdpi), adaptive icon (background + foreground + monochrome for themed icons), pre-Android 12 launch screen (`launch_background.xml`, light and dark), Android 12+ splash theme (`values-v31`, `values-night-v31`) with background colour and icon.
   - iOS: all AppIcon sizes (opaque), launch image, `LaunchBackground` colour set with light/dark variants wired into `LaunchScreen.storyboard`.
   - macOS: AppIcon set. Windows: multi-size `app_icon.ico`. Web: favicon, icons, maskable icons, manifest colours. Linux has no icon asset in the template and was left unchanged.
   - App names are now "Sudoku" (Android label, Windows title/product name, macOS display name, web).
2. Logic and statistics review (found and fixed)
   - Mistake limit is now fixed per game; changing it in Settings applies to the next game (it used to change the running game, which could retroactively alter hearts or allow ending the limit mid-game).
   - Hints are counted once per cell (dismissing and re-asking for the same hint used to count twice).
   - Stats are recorded exactly once per game (explicit guard), all disk writes go through one ordered queue so a late autosave can never resurrect a finished game, `startNew` / `startDaily` report whether a game really started.
   - Abandoned games (starting a new game while one is in progress) are not counted as played, won or lost; the win streak is unaffected. This is a deliberate rule.
3. Locked correct answers
   - A correct digit is permanent: other digits and notes are ignored (no mistake, no hearts/stat change), erase is ignored, and Undo/Redo can never remove or change it (they are skipped, not applied). Wrong entries and empty cells stay editable; fixing a wrong cell locks it.
4. UI / UX
   - Soft ambient background (two radial glows) on Home, Game and Statistics.
   - Settings redesigned into three grouped cards (Sound, Gameplay, Appearance) with independent switches and volume sliders for Sound Effects and Music; slider drags preview live without writing to disk, and are saved on release.
   - Removed the duplicate theme toggle from Home (Appearance lives in Settings). Opening Settings from a game pauses and resumes the timer.
   - Timer in a pill with a clearer pause/play state, difficulty tiles colour-coded, hearts and other micro-interactions kept.
5. Audio
   - 20 new sound effects synthesised in `tool/generate_audio.py` (marimba, bells, wood, soft sweeps with light reverb). A correct entry plays a marimba note that depends on the digit (a pentatonic scale), so play sounds musical rather than repetitive; separate sounds for notes, erase, undo, redo, mistake, hint, completed row/column/box, completed digit, win and loss.
   - One sound per action by priority, a 35 ms per-sound guard, and a single low-latency player per sound.
   - Background music: a 56 s ambient loop (`assets/music/ambient_loop.mp3`, 0.8 MB) with fades at both ends; it pauses when the app is in the background, stops and frees its player when turned off, and is restarted on the next interaction if the platform blocked autoplay (web).
   - Settings: sound effects on/off + volume, music on/off + volume, saved and restored on launch.

## Verified scenarios (controller/repository, stub run)

Fresh install, three-heart game, two mistakes persisted and restored after restart, locked cell ignores digits without a mistake, third mistake loses exactly once, no recounting after loss/win, loss and win persisted to stats, saved game removed after finish, replay resets the session, abandoned game not counted, mistake limit applies to the next game only, unlimited mode, hint counted once, hinted win counts for streak but never as best time, best time equals session time, daily challenge recorded and restored, paused time does not advance, audio preferences persisted/restored and live preview not persisted.

## Audio measurements

SFX: no clipping, DC under 0.002, peaks between -6 and -0.9 dBFS; tails trimmed. Music: -18.8 LUFS, peak -8 dBFS before in-app gain (default music level is 50% x 0.7).

## Known risks / next steps

1. Run `flutter pub get`, `flutter analyze`, `flutter test`, then play on a phone: the Flutter layer has never been compiled.
2. Listen to the audio and adjust (`tool/generate_audio.py`, then `assets/sounds` / `assets/music`); the mix was designed and measured, not heard.
3. Build Android and iOS once to confirm the native splash/icon resources (adaptive icon, `values-v31`, storyboard named colour) are accepted; iOS may ask to upgrade the storyboard format.
4. `audioplayers ^6.1.0` has not been resolved against pub.dev here. The MP3 loop may show a tiny seam on some players despite the fades.
5. Hard puzzles are graded as requested ~92-95% of the time; otherwise the closest easier grade is returned and labelled honestly.
6. Hint explanations cover singles; if elimination techniques were needed first, they are only named, not drawn.

## Points and revive (2026-12-12)

Points are awarded on wins (once per daily) and saved locally; one revive per game costs 120. Not compiled or tested. Pending: stats dashboard, Journey, achievements, profile, new modes, visual and audio redesign, learning assistant.

Journey (40 stages, stars, unlocks, challenge stages, zone bonus) added. Not compiled or tested.

Dashboard panel, player level, history and achievements added. Not compiled or tested.

Time Attack, No Mistakes, Survival and performance rating added. Not compiled or tested.

Journey zone colours and pop-in animations, animated result stars. Not compiled or tested.
