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
| ColoringPainter | background → fills → paint (clipped) → edges → outline → stickers on top |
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

Built in `lib/core/coloring/`: `parseSvgPath`, `PageGeometry` (parse once, fit, hit-test), `ColoringDocument`/`ColoringSession` (fills, brush strokes, 20-step undo, clear, completion), `kidPalette`, and `paintColoringPage` (fills → strokes clipped per region → region edges → outline), which also renders the gallery thumbnail. The sealed `Fill` type has `SolidFill`, `RainbowFill` and `GlitterFill` (colour + seed; equality ignores the seed, so glitter on glitter is a no-op), all drawn by `paintFill`. Four modes are wired: **tap fill**, **brush inside lines**, **free paint** and **color by number**. Completion for tap fill is every region filled (counters and, on the colour pages, the ground included). Letter, digit and shape pages have no ground region (ADR-073).

Brush inside lines (FR-COL-02), as built: the child picks the brush next to the palette (in a column at the side in landscape). The region under pointer-down is the stroke's clip region; a stroke that starts off every region draws nothing. A second finger is ignored while one draws. Points are kept in page units, at least 2 dp apart on screen; one width, 4.5% of the page's shorter side. Each stroke is one undo step. A bucket fill on a region removes that region's strokes (the bucket paints the whole region; undo restores them). Strokes are saved in the document as `strokes: [{region, color, width, points: [x, y, …]}]` (points rounded to 0.1), and malformed strokes are dropped on load. Strokes never complete a page on their own: a green done button appears once anything is painted and the step is not yet saved, and tapping it saves the Color step with 3 stars. Every stroke is redrawn each frame; baking finished strokes (as the drawing pad does) is left for when a device shows the need.

Free paint (FR-COL-03), as built: the third tool. A stroke may start anywhere on the page and is clipped only to the page; it has no region (`region` is left out when saved), so a bucket fill does not remove it. Region edges and the outline are drawn over all paint. Strokes are drawn in the order they were made; consecutive strokes with the same clip share one save and clip.

Color by number (FR-COL-04), as built: the "123" tool. The swatch row shows the page's `palette` (numbered 1…n, spoken by the nearest kid-palette name, so `#90CAF9` says "Sky blue"). Each region whose fill is not its `targetColor` colour shows `targetColor + 1` at a spot from `PageGeometry.labelSpots()`: a 14 × 14 grid search for the point with the widest clear circle on the visible part of the region, ties going to the middle (so a long bar, such as a colour page's ground, is numbered in its centre). Numbers are drawn by the screen painter only, never in thumbnails. A wrong colour fills nothing: the region's number wiggles (500 ms), the right swatch glows amber until the next pick or right fill, and the right colour's name is spoken. Completion is the tap-fill rule (every region filled).

Screen layout: the canvas and the palette share a column, and the palette keeps the height of its fullest set (fill mode) whatever the tool, so the picture never moves when the tool changes. Swatches are 64 dp with 6 dp gaps: five a row on a 360 dp phone, one row of 14 in landscape.

Ripple (FR-COL-01), as built: the fill is applied at once; `paintRipple` then draws the region's previous fill back outside a circle growing from the touch point (250 ms, reaching the farthest corner of the region at the end), with the region edge and outline redrawn on top.

Mixing pot (FR-COL-08), as built: `mixColors` in `mixing.dart` (pure Dart) follows the table above in either order; black darkens by 40% and white (except with red) lightens by 45%, named "Dark …"/"Light …"; a colour with itself stays; any other pair is the RGB average named after the nearest kid colour. The pot is a swatch: tap to open (amber ring), tap two plain colours (the first shows as a drop on the pot), and the mix fills the pot, becomes the selected colour (index 14, usable by fill and both brushes) and is spoken. Tapping the pot when another colour is chosen picks the mix again; tapping it again opens a new mix. Changing tool closes an open pot. The tools stand in a side column only where it fits between the top bar and the palette, the pot below them when there is room; otherwise they join the palette, so nothing overlaps on short screens.

Magic reveal (FR-COL-05), as built: a fifth tool (magic wand). `RevealMask` (pure Dart) keeps the rubs in page units and counts revealed cells on a 64 × 64 grid, only cells whose centre is inside a region; the rub radius is 7 % of the page's shorter side. The picture under the cover is the page filled with each region's `targetColor` from `palette` (kid colours by index where missing), so no reveal image is needed. At 90 % `ColoringSession.reveal` makes the picture the page in one undoable step, the cover fades over 600 ms and the fill tool comes back; with a card the step then saves as a finished page. Leaving the tool drops the cover; it is not saved.

Pattern fills (FR-COL-06), as built: `PatternFill(color, kind)` with `PatternKind` stripes, dots, checks and waves, saved as `{"type":"pattern","kind":…,"color":…}` (an unknown kind loads as unfilled). `paintPattern` draws a 75 % white tint of the colour, then the pattern in the colour on a 40-page-unit grid anchored at the page origin, so the same pattern continues across neighbouring regions; the swatch uses the same function. The swatch (index 15) paints in the last plain colour (one of the 12 or the mix); tapping it again when chosen moves to the next pattern. Fill only, like rainbow and glitter. On a 360 × 640 phone the extra swatch adds a palette row and the picture shrinks to about 184 dp.

Stickers (FR-COL-06), as built: `StickerPlacement(shape, center, size, rotation)` in page units, saved under `stickers` (a malformed one is dropped on load). The six shapes are `stickerShapes` in `lib/core/shapes/shape_paths.dart`, drawn in their `shapeColors` with a white border. The sticker tool puts the chosen sticker down where the finger lands (20 % of the page's shorter side), and the same touch can drag it; a finger on a placed sticker picks it up instead. `StickerGesture` (pure Dart) moves it with one finger and pinches and turns it about the midpoint of two, between 6 % and 70 % of the shorter side; a finger joining or lifting restarts from where the sticker is, so it never jumps. Letting go with its centre off the page removes it. Each gesture is one undo step (`placeSticker`, `updateSticker`, `removeSticker`). Stickers are drawn last, over the outline, so they look stuck on top (the design first had the outline over them). Magic reveal replaces the page, stickers included.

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

### Drawing pad: as built

`lib/core/drawing/`: `DrawStroke` and `DrawingDocument` (JSON, version 2: `aspect` = canvas width / height, 0.5–2.0, missing in version 1 and read as 1; coordinates and widths are fractions of the canvas WIDTH, so y runs 0..1/aspect, ADR-066), `DrawingSession` (tools, undo 50/redo, mirror, pressure), `ReplayPlayer` (2×, pauses capped at 300 ms) and `brush_renderer.dart` (all 8 brushes, 6 backgrounds, PNG render; `dart:ui` only, seeded so redraws match). `features/drawing/` has the controller (autosave, replay timer), the screen and `StrokeCache`, which bakes finished strokes to a `ui.Image`. Drawings are stored as `artworks` rows of kind `drawing` (ADR-019). The stamp brush doubles as the shape stamp tool (FR-DRW-03).

Canvas and layout (ADR-066): the canvas is a rectangle filling the space the tools leave. A new drawing takes the shape of that space (clamped to 0.5–2.0) until its first stroke; after that the shape is fixed and the drawing is fitted, centred and whole, on any other screen or orientation (`fitDrawingCanvas`). Portrait: Home and undo/redo/replay/clear on top (64 dp, the gaps shrink so they fit 360 dp), the canvas, then the tool dock. Landscape: a column each side, so the canvas has the full height: Home, colour, brush and size on the left, the actions and "more" on the right (its tray opens on the right); a column's gaps shrink to nothing before it would wrap into two. Left-handed children get the dock on the right in landscape and running right to left in portrait (ADR-053). Mirror reflects about the vertical centre (x = 0.5) whatever the shape.

Tools (ADR-071): two levels, so nothing scrolls on a 360×640 phone or larger. The dock has four 72 dp buttons showing the current colour (a big blob), brush (the stamp's shape while stamping), size (a dot) and paper (with the mirror sign while mirror is on). Each opens a tray over the canvas beside the dock (above it in portrait, beside it in landscape): colours; brushes; the 3 sizes; mirror and the 6 backgrounds. A tray is a grid of 80 dp cells with 72 dp choices, sized to the space so it never scrolls, and the canvas does not move when it opens. A pick sets the tool, is spoken (`draw.brush.*`, `draw.size.*`, `draw.mirror.*`, `draw.background.*` in the voice pack; colours and shapes by name) and closes the tray; the stamp brush turns the brush tray into the 6 stamp shapes instead. The same dock button again, or a tap on the shade over the canvas, closes a tray without drawing. Children of 2–3 get 4 brushes (crayon, paint, rainbow, stamp) and 6 colours (red to purple), others all 8 and 12 (`DrawingToolSet.forBand`, from the `AgeRules` band). The 256 px thumbnail is square, a non-square drawing letterboxed in its background; the parent export keeps the drawing's shape, 1536 px on the long side.

## Saving artwork

> **As built (ADR-016):** artwork is saved to the `artworks` table (`data_json` + `thumb_png`) via `ArtworkRepository`, not to files. Autosave runs 3 s after the last change, when the child leaves the page and when the app is paused. Unknown fill types in a saved document are dropped on load. The text below is the original plan.

`ArtworkRepository.save()`:

1. Write `data.json` (document)
2. Render `image.png` (1024 px) and `thumb.webp` (256 px) in an isolate
3. Upsert `artworks` row

Autosave every 10 s and on `AppLifecycleState.paused`. Particle brushes use a fixed seed per stroke so re-renders match.

Storage: app documents `/artwork/<profileId>/<artworkId>/`; on web, IndexedDB blobs.
