# Coloring and drawing engines

Both store vector data (fills and strokes), not only pixels, so undo, re-edit, replay and backup stay small and exact.

## Coloring (`lib/core/coloring/`)

| Class | Responsibility |
| --- | --- |
| PageGeometry | Parse region/outline SVG paths to `Path` once; bounds; fit + zoom |
| RegionHitTester | Tap → region: bounds prefilter, then `path.contains`; topmost wins |
| ColoringDocument | `Map<regionId, Fill>` + `List<PaintStroke>` + `List<StickerPlacement>` |
| Fill | sealed: SolidFill, RainbowFill, GlitterFill, PatternFill |
| PaintStroke | brush, color, width, points, clipRegionId? |
| ColoringController | Applies actions per mode, undo stack, autosave, completion |
| ColoringPainter | background → fills → paint (clipped) → stickers → outline on top |
| RevealController | Mask erase; revealed % on 64×64 grid |

### Actions and undo

`FillRegion`, `AddStroke`, `PlaceSticker`, `MoveSticker`, `Clear` — applied to an immutable document. Keep last 20 documents. Clear is undoable.

### Modes

| Mode | Rule |
| --- | --- |
| Tap fill | Hit-test → FillRegion; 250 ms ripple clipped to region |
| Brush inside | Region at pointer-down = clip region |
| Free paint | No clip; outline drawn on top |
| Color by number | Accept fill only if palette index == targetColor; else wiggle + hint |
| Magic reveal | Rub to erase mask; ≥ 90% completes |
| Pattern / sticker | Pattern fills per region; sticker layer drag/pinch/rotate |

Completion: tap fill and by-number when all regions filled; others when child taps "done".

### Color mixing

| Mix | Result |
| --- | --- |
| red + yellow | orange |
| blue + yellow | green |
| red + blue | purple |
| red + white | pink |
| any + black | darker shade |

### Implementation status

Built in `lib/core/coloring/`: `parseSvgPath`, `PageGeometry` (parse once, fit, hit-test), `ColoringDocument`/`ColoringSession` (fills, 20-step undo, clear, completion), `kidPalette`. Only `SolidFill` exists in the sealed `Fill` type, and only **tap fill** is wired. Completion for tap fill is every region filled (counters and ground included). Not built: ripple, rainbow/glitter/pattern fills, brush modes, stickers, mixing, reveal, artwork saving and the gallery.

## Drawing pad (`lib/core/drawing/`)

| Class | Responsibility |
| --- | --- |
| DrawingDocument | background id + strokes + stamps |
| DrawStroke | brush, color, width, points (+ pressure, timestamp) |
| BrushRenderer impls | Crayon (texture shader), Marker, Paint (blur mask), Chalk, Rainbow (hue by arc length), Glitter (seeded particles), Neon (glow pass), Stamp (image every n px) |
| StrokeBaker | Every 20 strokes or 1 s idle → bake to `ui.Image` |
| MirrorTransform | Mirror live points across vertical centre |
| ReplayPlayer | Replay at 2× using timestamps |
| DrawingController | Pointer handling, undo/redo (50), autosave, export |

## Saving artwork

> **As built (ADR-016):** artwork is saved to the `artworks` table (`data_json` + `thumb_png`) via `ArtworkRepository`, not to files. Autosave runs 3 s after the last change, when the child leaves the page and when the app is paused. Unknown fill types in a saved document are dropped on load. The text below is the original plan.

`ArtworkRepository.save()`:

1. Write `data.json` (document)
2. Render `image.png` (1024 px) and `thumb.webp` (256 px) in an isolate
3. Upsert `artworks` row

Autosave every 10 s and on `AppLifecycleState.paused`. Particle brushes use a fixed seed per stroke so re-renders match.

Storage: app documents `/artwork/<profileId>/<artworkId>/`; on web, IndexedDB blobs.
