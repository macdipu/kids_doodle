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
