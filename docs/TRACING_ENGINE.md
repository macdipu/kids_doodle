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

## Tests

- Recorded pointer traces for every card: one good, one sloppy, one wrong order, one reversed direction
- Expected stars per trace in fixtures
