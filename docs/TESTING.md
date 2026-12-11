# Testing, error handling and performance

## Error handling

A child never sees an error message.

| Failure | Fallback |
| --- | --- |
| Missing audio | On-device TTS, else silent |
| Missing image / Rive / Lottie | Placeholder; built-in confetti painter |
| Corrupt stroke/page JSON | Card hidden (validator should prevent) |
| DB write fails | Retry once; keep in memory and retry later |
| Artwork save fails | Keep in memory; parent-only notice |
| Invalid / newer backup | Parent message; nothing changed |
| Web storage unavailable | Play in memory; Parent Zone banner |
| Uncaught exception | `runZonedGuarded` + `FlutterError.onError` → log → item hub |

Local log: last 500 entries in `app_log.txt`, viewable/shareable from Parent Zone → About. No upload.

## Test levels

| Level | What | Tools |
| --- | --- | --- |
| Unit | Tracing matcher/scorer with recorded traces, hit-test, undo, difficulty, unlock, rewards, backup round-trip | test, mocktail |
| Content | Validator over all packs | tool/validate_content.dart |
| Database | DAOs in-memory; migration per version | drift_dev |
| Widget | Each screen with fake services | flutter_test + Riverpod overrides |
| Golden | Trace guide, coloring render, palette, reward, one card per script | golden files |
| Integration | Profile → trace A → color A → game → reward → backup → import | integration_test on Android, iOS, Chrome |
| Performance | 300-stroke drawing and coloring frame timing | flutter drive --profile |
| Playtest | 3–5 children per milestone | Observation checklist |

## Widget-test pitfalls

- A live drift stream watched inside `testWidgets` blocks later database writes until the fake clock advances, which hangs the test. Override streams with fixed values or a fake repository, and run database calls through `tester.runAsync`, alternating with `pump` (see `settle` in `test/features/child_flow/child_flow_test.dart`).
- `go_router` `go` replaces the stack, so a pending `push` future never completes; tests (and code) must not rely on it.

## Performance budgets

| Item | Budget |
| --- | --- |
| Frame time (reference device) | < 16 ms avg, < 25 ms p95 |
| Pointer-to-ink | < 50 ms |
| Tap-fill | < 100 ms |
| Content load | < 400 ms (isolate) |
| Audio start | < 80 ms (preloaded) |
| Artwork save | < 500 ms, off UI thread |
| Android download | < 80 MB |
| Web initial | < 15 MB |

Reference device: 2 GB RAM Android phone (Galaxy A03 class).

## Integration and performance tests

- `integration_test/app_flow_test.dart` — the Integration row above: a grown-up passes the gate and adds a child (Mia, 3–4) → profile select → ABC Forest → A → Meet → Watch → dot trace (the shipped stroke set replayed as finger moves) → reward → Color (tap-fill every region) → reward → Play (letter to picture, every round) → reward → Parent Zone → Backup → Save → progress wiped → Restore → the same progress, rewards and child are back. The share sheet and file picker are OS screens a test cannot drive, so `BackupFiles` is replaced by an in-memory fake; the zip is still made and read by the real `BackupService` through the real Backup screen. Native runs use an in-memory database, so a run never touches an installed app's data.
- `integration_test/perf_test.dart` + `test_driver/perf_driver.dart` — the Performance row: free trace of A–E with samples every 4 px, 304 drawing strokes spread over all 8 brushes (zigzags, 31 samples, one every 8 ms ≈ a 120 Hz panel), and coloring (120 quick taps on the 12-region grapes page, then 60 brush strokes). Per phase it reports `FrameTiming` summaries (`watchPerformance`) and an input-to-ink estimate: for each simulated pointer event, the time until the first frame that started after it finished rasterising. That is only the app's share; the touch panel and display add their own latency on a phone. Skipped in debug.

```bash
flutter test integration_test -d <device>            # flow (perf test skips in debug)
flutter drive --profile --no-dds --driver=test_driver/perf_driver.dart \
  --target=integration_test/perf_test.dart -d <device>  # writes build/perf/perf_summary.json
```

Windows desktop: the project has no `windows/` folder, so `-d windows` cannot run. Web: `flutter test integration_test -d chrome` is not supported by Flutter ("Web devices are not supported for integration tests yet"); `flutter drive -d chrome` needs a chromedriver on port 4444. Both test files compile for the web.

## Web build (offline)

Release command (ADR-065; hard rule 1, NFR-06/07): never build the web app without `--no-web-resources-cdn`, or CanvasKit/skwasm load from `www.gstatic.com`.

```bash
dart run tool/build_web.dart          # flutter build web --release --no-web-resources-cdn, then checks
dart run tool/build_web.dart --wasm   # same with --wasm
dart run tool/build_web.dart --db-only  # recompile web/drift_worker.js after a drift upgrade
dart run tool/build_web.dart --check  # only check web/ and an existing build/web
```

The script checks `web/sqlite3.wasm` against the pinned sha256 and the `sqlite3` version in `pubspec.lock`, recompiles `web/drift_worker.js` from `tool/drift_worker.dart`, builds, and fails if `build/web` would fetch anything from Google: CanvasKit not local, no local `fontFallbackBaseUrl`, no bundled Roboto, or any gstatic/googleapis URL other than the two dead defaults in Flutter's loader and engine. It downloads nothing. `test/tool/web_offline_test.dart` runs the same checks in `flutter test` (the `build/web` scan only when a build exists).

`web/sqlite3.wasm` source: `https://github.com/simolus3/sqlite3.dart/releases/download/sqlite3-3.9.3/sqlite3.wasm`, sha256 `e7451780e78c56ff864fe9317a0fbcd6aeb2e8de3beba7f5efd963202f7ec3d9`. When `sqlite3` is upgraded, take `sqlite3.wasm` from the release with the new version's tag and update `tool/web_offline.dart` and ADR-065.

Checked 2026-12-11 (wasm build, headless Chrome 158, served from localhost with COOP/COEP headers, every other host made unresolvable with `--host-resolver-rules`): the app loaded, the splash play button led to the home map, drift opened the database with OPFS + locks (`drift_db` in OPFS) after loading `drift_worker.js` and `sqlite3.wasm`, and the server saw no request for a missing file. The JS-only build and other browsers (Safari, Firefox) were not opened; no browser was taken offline after a first visit.

## Measurements 2026-12-11

**Indicative only.** Everything below ran on an Android emulator (`sdk_gphone16k_x86_64`, API 36, Impeller on OpenGL ES through the emulator's host GPU) on a Windows desktop, and on the desktop's own browser toolchain. It is **not** the reference 2 GB low-end phone: the CPU and GPU are far faster, and graphics memory is accounted differently. No NFR is marked done on these numbers.

| Target | Measured | Result on emulator |
| --- | --- | --- |
| Integration flow (profile → trace A → color A → game → reward → backup → import) | Passes on the emulator (`flutter test integration_test -d emulator-5554`, 24 s) | Pass. Chrome not run (no chromedriver); iOS not available |
| NFR-01 ≥ 55 fps | Profile build. Frames are produced at about the 60 Hz vsync rate while a finger moves (≈ 780 frames for ≈ 13 s of strokes per brush), but 14–22% of frames took longer than 16.7 ms to rasterise (raster p90 16.3–16.9 ms, p99 17.9–21.1 ms, worst 19–45 ms). Build (UI thread) time is tiny: average 0.4–2.1 ms, p99 ≤ 7 ms, one frame over budget in the whole run | Borderline: raster-bound at the budget edge. Re-measure on the reference phone |
| TESTING budget: frame < 16 ms avg, < 25 ms p95 | Raster average 9.8 (tracing) to 14.4 ms (paint brush); p99 ≤ 21.1 ms everywhere, so p95 < 25 ms | Pass |
| NFR-01 input-to-ink < 50 ms | App's share (event → frame rasterised): median 18–27 ms, p90 31–35 ms, p99 35–47 ms, worst 40–62 ms across tracing, every brush and coloring | Pass for the app's share at p99; a phone's touch and display latency (often 20–40 ms) come on top |
| NFR-02 cold start < 2.5 s | Release APK, `am start -W` after `force-stop`, 6 runs: TotalTime 642–698 ms (to the native launch window). Profile `--trace-startup`, 3 runs: engine start → first Flutter frame rasterised 741–785 ms (framework ready at 347–411 ms) | Pass (even adding the two, which overlap, ≈ 1.5 s) |
| NFR-02 web first load < 6 s | Not measured (no browser timing harness) | — |
| NFR-03 transitions < 300 ms | Not measured | — |
| NFR-04 Android < 80 MB | `flutter build apk --release --split-per-abi`: arm64-v8a 27.3 MB, armeabi-v7a 25.7 MB, x86_64 28.6 MB; universal APK 69.3 MB | Pass (the Play download from an AAB is the per-ABI size) |
| NFR-04 web initial < 15 MB | `flutter build web --release` (JS): main.dart.js 4.0 MB + CanvasKit 5.5 MB (`canvaskit/chromium`) + packs JSON 0.6 MB + home music 0.67 MB + effects 0.14 MB + manifests ≈ 11.1 MB raw, ≈ 4.3 MB gzip. `--wasm` builds: main.dart.wasm 3.3 MB + skwasm 3.6 MB ≈ 8.5 MB raw with the same assets, ≈ 3.7 MB gzip. The other six music loops (4 MB) load per world | Pass |
| NFR-05 peak memory < 350 MB | `dumpsys meminfo` every second through the perf run: steady 150–215 MB PSS while tracing, drawing and coloring, but short spikes to 276, 316 and **406 MB PSS** (1–2 s each) whenever the drawing autosaved or was left. After the thumbnail fix (ADR-064), same run and sampling, back to back with `master`: peak **172 MB PSS**, no spikes (before: spikes to 250, 276, 349 and 379 MB) | Pass on the emulator after ADR-064 (see below); reference phone not checked |

**The memory spikes come from the drawing's gallery thumbnail.** `renderDrawingPng` (`lib/core/drawing/brush_renderer.dart`) re-records every stroke into one picture for the 256 px preview each time the drawing autosaves (3 s after the last change) or is left. Chalk and crayon draw one small circle per few pixels of line, so 300 strokes make tens of thousands of draw calls. An on-device probe rendering only the thumbnail of the same 304 strokes grew native heap by ≈ 80 MB per render (38 chalk strokes alone ≈ 50 MB), held until the next garbage collection. The live canvas is not affected: `StrokeCache` adds one stroke at a time to a baked image. On the emulator part of this is the GL driver's guest-side buffers, so a real phone may show less; it still has to be checked there. Likely fixes, not done here: make the thumbnail by scaling the already baked `StrokeCache` image, or skip the grain and dust specks at thumbnail size.

**Fixed (ADR-064).** `DrawingThumbnailer` now scales the baked `StrokeCache` image down to 256 px, falls back to a speck-free vector render when no current baked image is available, reuses the last PNG when the strokes have not changed, and disposes every picture and image it makes. Re-measured on the same emulator with the same perf run (`flutter drive --profile … perf_test.dart`, 300 strokes), sampling `dumpsys meminfo` about once a second, first on the fixed branch and then on `master`: `master` rose from 94 to about 170 MB with spikes to 250, 276, 349 and 379 MB PSS during the drawing part; the fixed build rose smoothly from 92 to 172 MB PSS with no spike. The parent's export still renders from the vector strokes (`renderDrawingPng`, full texture). Coloring saves (`renderPagePng`) were checked: they draw fills, plain path strokes and at most 400 glitter sparkles per region, so they were left as they are.

Other findings from these runs:

- The trace board stayed empty when the trace screen opened before the content packs had loaded (fixed; only reachable by direct navigation, since home and hub load the packs first). `ColoringController` and `GameHostController` read the packs the same way once, at build; they were not changed because nothing in the app opens them before the packs are loaded.
- Web: `AppDatabase.open()` calls `driftDatabase(name: …)` without `web:` options, which throws `ArgumentError` on the web, and `web/` has no `sqlite3.wasm` or drift worker. The web build therefore has no database. Fixed by ADR-065 (see Web build below).
- Web: by default the Flutter web build loads CanvasKit from `www.gstatic.com` and fallback fonts from `fonts.gstatic.com`. That is network traffic to Google (hard rule 1, NFR-06/07). Build with `--no-web-resources-cdn` and bundle the fonts; the sizes above are of the files in `build/web`, which are the same either way. Fixed by ADR-065 (see Web build below).
- `flutter build web` reports that `flutter_tts` 4.2.5 is not WebAssembly-clean (JS interop casts); the `--wasm` build still compiles and falls back to JS where needed.
- The integration test logs `Music failed (ignored): Connection aborted` / `Loading interrupted` when screens change faster than a music track loads; just_audio cancels the old load. Harmless and silent, as intended.
- The engine put no frame events in the VM timeline on this emulator (Impeller), so the `traceAction` timeline (`build/perf/tracing_timeline.timeline.json`) has only Dart and GC events; frame times come from `FrameTiming`.

## CI (GitHub Actions)

1. `dart format --set-exit-if-changed .`
2. `flutter analyze` (very_good_analysis)
3. `flutter test --coverage` (≥ 80% on core engines/services)
4. `dart run tool/validate_content.dart`
5. Build Android AAB, iOS (no codesign), web `--wasm`

## Playtest checklist

- [ ] Child finds the start dot without help
- [ ] Child understands a wrong drop is OK
- [ ] Child finishes an activity alone
- [ ] Child returns home without help
- [ ] No moment of frustration > 10 s
