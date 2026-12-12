# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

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

## Current status

Phase 0/1 is under way: the Flutter project exists and a child can go from profile select through the home map, hub, Meet, Watch, tracing, coloring (tap fill, brushes, free paint, colour by number, magic reveal, patterns, stickers, mixing pot), seven drag games, memory cards and rewards. A second, activity-first path (home → activity → letter, then on to the next letter in the same activity) runs beside the letter hub (ADR-022). 30 picture cards (10 animals, 10 birds, 10 fruits; ADR-023) have Meet, Color and Play (picture memory), and 10 word cards (CAT, DOG…; ADR-024) are traced letter by letter, all grouped by a category row in the activity picker. There is also a gallery, a drawing pad (8 brushes, replay, autosave), a parent zone (progress report, per-child settings, screen-time limit, backup, picture export) and an idle hint while tracing. Uppercase A–Z content ships. `docs/STATUS.md` lists every requirement as done, partial or not started; read it before picking up work. Voice is on-device text-to-speech only, the app is English only, and nothing has been tried on a device yet.

Environment notes: Flutter 3.50 / Dart 3.14. The template uses `package:material_ui/material_ui.dart` (not `flutter/material.dart`). Generated `*.g.dart` / `*.freezed.dart` files are committed; rerun build_runner after changing a `@riverpod`, `@freezed` or drift file.

## Commands

```bash
dart run build_runner build --delete-conflicting-outputs
dart run tool/validate_content.dart
flutter analyze
flutter test
flutter test integration_test
```

Run a single test / subset:

```bash
flutter test test/core/tracing/trace_fixtures_test.dart
flutter test --plain-name "free trace scoring"
flutter run -d chrome            # web;  flutter build web --wasm for release
```

## Definition of done

- Requirement ID referenced in the PR/commit (e.g. `FR-TRC-05`)
- Unit tests for engine/service logic; widget test for new screens
- `flutter analyze` clean, content validator passes
- Runs at ≥ 55 fps on the reference low-end Android device for drawing/tracing changes
- No new package that makes network calls


## Architecture (big picture)

Five layers, each depending only on those below: Presentation → State/nav (Riverpod, go_router guards) → Engines (pure Dart) → Services → Data (bundled assets, drift DB, artwork files). Details in `docs/ARCHITECTURE.md`.

- **Progress flow:** activities finish through `saveCompletion` (`features/reward/save_completion.dart`), which calls `ProgressService.recordResult`. In one DB transaction that upserts `card_progress` (best result kept), inserts `activity_log`, adds reward stars and grants the card's sticker, and returns a `CompletionOutcome`. `saveCompletion` retries once, refreshes the hub/picker/sticker providers and sets `lastCompletionProvider`; the screen listens for that and goes to `/reward`. Don't write progress/reward rows from anywhere else.
- **Engines vs screens:** each activity is a pure-Dart engine in `lib/core/<engine>/` (`TraceSession`, `ColoringSession`, `StrokeAnimator`) driven by a Riverpod controller that owns it and a screen that feeds pointer events. Per-move changes repaint through a `repaint` listenable on the controller, not through Riverpod state, so state only changes on coarse events.
- **Navigation:** go_router with redirect guards in `app/router.dart` (no active child → `/profiles`; `/parent*` needs a fresh gate pass but no child). Use `context.push` for forward navigation and `context.go` for home and after a step finishes; step screens refresh the hub by invalidating providers, because a `go` replaces the stack and a pending `push` future never completes.
- **Content pipeline:** `ContentRepository` loads JSON packs from `assets/packs/<pack>/` (installed via `PackManager`); everything is looked up by script-prefixed card id. Adding a letter, page or game round is a data change plus `tool/validate_content.dart`, not a Dart change. New games implement `GameDefinition`, register in `GameRegistry`, and get round data from `games/<game_id>.json`.
- **Error handling:** failures degrade silently for children (missing audio → TTS → silence; missing art → placeholder; failed DB write → retry once, keep in memory). Parent-only notices are the only visible errors. Table in `docs/TESTING.md`.

## Testing gotchas

- Do not watch a live drift stream (e.g. `profilesProvider`) in a `testWidgets` test that also writes to the database: the stream's query only completes when the fake clock advances, which blocks the next write and hangs the test. Override the stream with a fixed value or a fake repository, and use `tester.runAsync` (with `pump` between real waits) for database calls. See `test/features/child_flow/child_flow_test.dart` (`settle`) and `test/features/parent_gate/parent_flow_test.dart` (`FakeProfileRepository`).
- Engine tests replay simulated pointer traces over the real shipped stroke sets (`test/core/tracing/`); content changes can therefore break tests, which is intended.

## Conventions beyond the hard rules

- Lints: `very_good_analysis`, zero warnings; run `dart format` before committing.
- Commits are conventional with requirement IDs, e.g. `feat(trace): free trace scoring (FR-TRC-05)`; branches `feat/…`, `fix/…`, `content/…`.
- Branch: the default branch is `master`.
- Where to look: **status → `docs/STATUS.md`**; behaviour → `docs/REQUIREMENTS.md`; schema → `docs/DATA_MODEL.md`; JSON formats → `docs/CONTENT_SPEC.md`; tracing/scoring → `docs/TRACING_ENGINE.md`; coloring/drawing → `docs/COLORING_DRAWING.md`; games → `docs/GAMES.md`; kid UX → `docs/UX_GUIDELINES.md`; past choices → `docs/DECISIONS.md`.

## Skills to load when needed

Load a skill only when the task calls for it, not all at once. Project rules above win over a skill's defaults (e.g. no `http` package, `package:material_ui`, no network code).

- Writing or changing Flutter/Dart code → `flutter-skills:flutter-dev`
- New screen or widget → `flutter-add-widget-test` (widget test is required by Definition of done)
- Engine or service logic (`lib/core/**`) → `dart-add-unit-test`
- Before finishing / committing → `dart-run-static-analysis` (`flutter analyze` must be clean)
- Overflow or unbounded-constraint errors → `flutter-fix-layout-issues`
- Flame physics/sprite games → `flutter-flame-games`
- Finding callers, call chains or structure → `codebase-memory`
