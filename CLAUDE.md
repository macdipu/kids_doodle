# CLAUDE.md — instructions for AI coding assistants

Read this before changing code. Specs live in `docs/`; the source of truth for behaviour is `docs/REQUIREMENTS.md`.

## Project in one paragraph

Smart Kids Doodle is an offline Flutter app (Android, iOS, Web) for children aged 2–6: tracing letters/numbers/shapes, coloring, drawing and mini-games. There is **no backend**. All data is stored on the device in a drift database; content is bundled JSON + assets.

## Hard rules

1. **No network code.** Do not add HTTP clients, Firebase, analytics, crash reporters, ad SDKs or remote config. The only data that leaves the device is a backup file the parent exports.
2. **No text for children.** Child screens use icons + audio only. Text is allowed only in Parent Zone.
3. **Everything external is behind the parent gate**: settings, links, sharing, export, purchases.
4. **Touch targets ≥ 64 dp** (primary ≥ 72 dp). No swipe navigation, no hidden gestures.
5. **Never show an error to a child.** Fall back silently (see `docs/TESTING.md` → error handling) and log locally.
6. **Engines are pure Dart.** `lib/core/tracing`, `coloring`, `drawing`, `drag_game` must not import Flutter widgets (only `dart:ui` geometry types where needed) so they stay unit-testable.
7. **Content is data.** Never hard-code letters, words, pages or game rounds in Dart; add them to `assets/` JSON and run the validator.
8. **Card ids include the script** (`latin_A`, `bengali_অ`). Progress is keyed by card id.

## Stack

- State: flutter_riverpod + riverpod_generator (code-gen providers)
- Navigation: go_router with typed routes and redirect guards
- Models: freezed + json_serializable
- Database: drift (SQLite; SQLite-WASM on web)
- Rendering: CustomPainter + Listener for tracing/drawing/coloring
- Games: Flame only for physics/sprite games; others are plain widgets
- Animation: rive (mascot), lottie (rewards)
- Audio: just_audio + audio_session; flutter_tts fallback

## Folder conventions

```
lib/core/<module>/       # domain, db, services, engines, shared widgets
lib/features/<feature>/  # <feature>_screen.dart, widgets/, <feature>_controller.dart
test/ mirrors lib/
```

- One public widget per file; file names snake_case.
- Controllers are `Notifier`s; screens are `ConsumerWidget`s.
- Repositories wrap DAOs; UI never imports DAOs.

## Commands

```bash
dart run build_runner build --delete-conflicting-outputs
dart run tool/validate_content.dart
flutter analyze
flutter test
flutter test integration_test
```

## Definition of done

- Requirement ID referenced in the PR/commit (e.g. `FR-TRC-05`)
- Unit tests for engine/service logic; widget test for new screens
- `flutter analyze` clean, content validator passes
- Runs at ≥ 55 fps on the reference low-end Android device for drawing/tracing changes
- No new package that makes network calls
