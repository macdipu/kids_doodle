# Tracing engine

Pure Dart in `lib/core/tracing/`. The widget layer only feeds pointer points and paints state.

## Classes

| Class | Responsibility |
| --- | --- |
| StrokeGeometry | Normalised stroke → canvas space; resample to 4 px; cumulative arc length |
| TraceConfig | mode, tolerance, snap, enforce order, idle hint seconds |
| TraceSession | current stroke, progress per stroke, samples, start time; onPointerDown/Move/Up |
| PathMatcher | Nearest point on current stroke at or ahead of progress (windowed) |
| TraceScorer | Accuracy and stars |
| TraceState (freezed) | UI snapshot: stroke index, progress, ink, status, hint flag |
| TraceController (Notifier) | Owns session, idle timer, audio cues, saves result |
| TracePainter | Paper, guide per mode, completed ink (cached), live ink |
| StrokeAnimator | Watch step: hand walks strokes at 300 px/s |

## States

`idle` → touch near start dot → `tracing` → progress ≥ 0.95 → `strokeDone` → next stroke or `letterDone` → `rewarding`.

Lifting the finger keeps progress; the next touch must start within tolerance of the current progress point.

## Matching (per pointer move)

```dart
void onPointerMove(Offset p) {
  final g = geometry[current];
  final hit = matcher.nearest(g, p, from: progressLen, window: g.length * 0.15);
  final inside = hit.distance <= tolerancePx;
  samples.add(Sample(p, inside));
  if (!inside) { state = state.copyWith(offPath: true); cue(Cue.offPath); return; }
  if (hit.arcLen > progressLen) progressLen = hit.arcLen;   // forward only
  final drawPoint = config.snap ? hit.point : p;            // dot mode snaps
  ink[current].add(drawPoint);
  if (progressLen / g.length >= 0.95) completeStroke();
}
```

- `tolerancePx = glyphHeightPx × toleranceFor(ageBand, inputKind)` — toddler 0.10, preK 0.08, kinder 0.05; mouse +0.02; curved scripts +0.01.
- Touches near another stroke's start are ignored; correct start dot pulses.
- `isDot` strokes complete on a tap within tolerance.

## Scoring

```
coverage  = mean(final progress per stroke)          // 0..1
precision = insideSamples / allSamples                // 0..1
accuracy  = round(100 × coverage × (0.4 + 0.6 × precision))
stars     = accuracy < 50 ? 1 : accuracy < 80 ? 2 : 3
```

Dot-guide mode always gives 3 stars on completion.

## Rendering

- `Listener` (raw pointer events) for low latency
- Completed strokes cached in a `ui.Picture`; only the live stroke repaints
- `RepaintBoundary` around the canvas
- Brushes implement `BrushRenderer.paint(Canvas, List<Offset>, BrushStyle)` (shared with drawing pad)

## Script notes

| Script | Rule |
| --- | --- |
| Bengali / Devanagari | Headline bar is its own last stroke; vowel signs are separate cards |
| Arabic | Right-to-left strokes; isolated forms first |
| Hangul / Kana / Han | Strict stroke order and start point |
| Tamil / Sinhala / Thai | Resample at 3 px; +1% tolerance |

## Implementation notes

Built in `lib/core/tracing/`: `StrokeGeometry`, `PathMatcher`, `TraceConfig`, `TraceScorer`, `TraceSession`, `StrokeAnimator`. `TraceState` is not a class: the controller exposes a small freezed `TraceViewState` (status, active stroke, cue, stars), while ink and progress are read from the session by the painter.

- `TraceSession.cue` signals `offPath`, `wrongStroke`, `strokeDone` and `letterDone`. The painter shows a pulse ring for `wrongStroke` and a warm band for `offPath`; nothing voices them yet.
- `TraceHint` (pure) gives the idle-hint hand position; the controller arms a 5 s timer after each lift in guided modes. Kinder children get `arrowGuide` in place of `dotGuide`.
- A touch must begin within tolerance of the *current progress point* of the active stroke, so after lifting the finger the child resumes where they stopped.
- With `enforceOrder` off, any unfinished stroke whose progress point is under the finger can start.
- `glyphHeightPx` is taken as 75% of the canvas height.
- Memory mode (FR-TRC-06, ADR-050): `MemoryTrace` (`memory_trace.dart`, pure) keeps the timeline. The letter's guide shows while a hand writes it at 400 px/s (`StrokeAnimator`), stays 0.8 s, then hides; touches during the show are ignored. Then the board is blank except an unnumbered dot on the active stroke's start, since a touch must still begin there. The hint button sets the guide visible for exactly 1 s (`MemoryTrace.hintSeconds`; pressing again restarts it). The session is an ordinary `TraceSession` in `TraceMode.memory`: not guided (no idle hand), no snapping, ink only where the finger is on the path, scored like free trace. `TraceConfig.forAge` adds 3 % of glyph height (`memoryExtra`) because nothing on the board shows the path, so kinder gets 8 %, the same as preK with a guide. The warm off-path band is not drawn, as it would reveal the letter. The controller advances the show by 33 ms per timer tick (so tests run it on the fake clock) and saves the result as `StepType.freeTrace`.
- Trace inks (FR-TRC-09, ADR-047): `TraceInkRenderer` (`trace_ink.dart`) draws the session's ink in one of five styles and caches each stroke's path and texture points, adding only new points per frame. The ink is saved per child in `ProfileSettings.traceBrush`; it never affects scoring.
- **Stroke fit (ADR-058):** the uppercase sets are generated by `tool/gen_uppercase_fit.dart` from the centre line of their coloring-page glyphs (lowercase, digits and shapes are generated together with their pages, so they match by construction). Frame: the page's first region's box, inset 55 px top and bottom, maps to 0.1–0.85 and is centred at x = 0.5. The first region is the letter, so removing the ground bar (ADR-073) did not move any frame; only A's strokes were refitted, to its new crossbar. `test/tool/uppercase_fit_test.dart` checks every point lies on its glyph. None of the sets is fitted to a school font. New scripts are drawn in the stroke editor (below).

## Stroke editor (FR-TRC-11, ADR-068)

A developer tool for new scripts and a future school font, in `tool/stroke_editor/`. It is its own Flutter entry point: nothing in `lib/` imports it (a test checks), so it is never in the app. It reads the packs the app already bundles and reuses the app's `StrokeSet` model, page path parser and `TraceSession`.

```bash
flutter run -d chrome -t tool/stroke_editor/main.dart
flutter build web -t tool/stroke_editor/main.dart -o build/stroke_editor   # not build/web: that is the app (ADR-065)
```

- **Open:** pick a stroke set from the bundled packs (its page `page_<id>` is opened as the backdrop), import a `.json` file, paste JSON, or start a new set by id. Any page can be picked as the backdrop, or none.
- **Frame:** how the 0–1 square lies on the page. "Glyph box" is the ADR-058 rule (first region's box inset 55 px at top and bottom = 0.1–0.85, centred), for the capitals. "Fit strokes to glyph" centres the strokes' own box on the glyph regions inset N px (lowercase 52, digits 54, the half line widths of their generators). "Whole page" stretches the square over the page. The frame is fixed while you edit; "Refit" recomputes it.
- **Edit:** strokes show their order number at the start and arrows along the way. Drag a point to move it; Delete removes the selected point (a stroke keeps two, a dot one). "Add points" inserts after the selected point; "New stroke" starts a stroke at the tap. Per stroke: draw earlier / later, reverse, resample, make a dot (or a stroke again), insert a point after the selected one, delete. Ctrl+Z / Ctrl+Y undo and redo.
- **Resample:** the generators' rule: the stroke is split where it turns more than 50°, each piece is spaced evenly, and the spacing (from 0.03) shrinks or grows by 10 % until there are 12–40 points; corners stay points.
- **Checks (live):** each point against the glyph with `test/tool/uppercase_fit_test.dart`'s rule: inside a `letter` / `digit` region (or the page's first region when none is labelled so) and not in a `counter`, or within 16 page px of it (red when not); at least 90 % of points 15 px or more inside (orange rings mark the rest). Also the validator's stroke rules and the 12–40 count.
- **Simulate trace:** a finger walks every stroke in order through a real `TraceSession` (free trace, preK tolerance, a 1000 px board, as `test/core/tracing/trace_fixtures_test.dart`), animated on the board; the result (complete or not, accuracy, stars, progress per stroke) is shown and logged.
- **Save:** "Save file" downloads `<id>.json` on the web (and prints it to the console); "Copy" and "Print" too. The file is byte for byte the shipped format (one compact line, 3 decimals, `"isDot":true` last, a newline). Copy it into `assets/packs/<pack>/strokes/`, then run `dart run tool/validate_content.dart` and `flutter test test/core/tracing/`. A set that a generator writes (capitals, lowercase, digits, shapes) is overwritten when the generator runs again: change the generator for those, or move the set out of it.

The pure logic (`stroke_edits.dart`, `glyph_check.dart`, `trace_replay.dart`, `stroke_json.dart`) is tested in `test/tool/stroke_editor_test.dart`, the screen in `test/tool/stroke_editor_screen_test.dart`.

## Tests

- Simulated pointer traces for every card (generated from the stroke data, not recorded from a finger): one good, one sloppy, one wrong order, one reversed direction. See `test/core/tracing/trace_fixtures_test.dart`. Recorded real-finger traces are still to do
- Expected stars per trace in fixtures
- Memory trace (`test/core/tracing/memory_trace_test.dart`): the show and 1 s hint timeline; for A–Z and 0–9, a trace drifting 6 % of glyph height scores 3 stars from memory (and does not get through with free trace's kinder tolerance), and a 400-point random scribble scores 1 star. `test/features/trace/memory_trace_flow_test.dart` runs the screen: show, hide, hint, finish, saved as free trace
