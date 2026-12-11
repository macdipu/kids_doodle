# Content spec

All learning content is data. A build-time validator (`tool/validate_content.dart`) fails CI on any error.

## Layout

```
assets/
  packs/
    voice_en/  script_latin/  (later: voice_bn/ script_bengali/ ...)
      pack.json
      cards/*.json  strokes/*.json  pages/*.json  games/*.json
      audio/**.m4a  images/**.webp  fonts/*.ttf
  audio/common/{sfx,music}/*.m4a
  rive/*.riv  lottie/*.json
```

## pack.json

```json
{
  "id": "script_latin",
  "type": "script",
  "version": 1,
  "minAppVersion": "1.0.0",
  "fonts": ["fonts/school_latin.ttf"],
  "worlds": ["abcForest", "beach123", "shapeMountain", "colorLake"]
}
```

## Card

```json
{
  "id": "latin_A", "type": "letterUpper", "script": "latin",
  "world": "abcForest", "order": 1, "display": "A", "buddyAnimal": "ant",
  "names":  {"en": "audio/letters/a_name.m4a"},
  "sounds": {"en": "audio/letters/a_sound.m4a"},
  "pictureWordsByLocale": {
    "en": [
      {"word": "Apple", "image": "images/words/apple.webp", "audio": "audio/words/apple.m4a"},
      {"word": "Ant",   "image": "images/words/ant.webp",   "audio": "audio/words/ant.m4a"}
    ]
  },
  "strokeSetId": "latin_A", "coloringPageId": "page_latin_A",
  "gameIds": ["balloon_pop", "feed_monster"]
}
```

### Picture and word cards (FR-CNT)

Picture cards (`"type": "picture"`: animals, birds, fruits) are built; word cards are planned and the app does not read them yet. A picture card has no `script` and no picture words. Its picture is its coloring page drawn fully coloured (each region in its `targetColor`), so it needs a `coloringPageId`. `display` is spoken, never shown. A shipped card:

```json
{
  "id": "animals_cat", "type": "picture", "category": "animals",
  "world": "natureGarden", "order": 1, "display": "Cat",
  "names": {"en": "audio/animals/cat.m4a"},
  "coloringPageId": "page_animals_cat",
  "gameIds": []
}
```

A planned word card:

```json
{
  "id": "word_en_CAT", "type": "word", "category": "words",
  "world": "abcForest", "order": 1, "display": "CAT",
  "image": "images/words/cat.webp",
  "letters": ["latin_C", "latin_A", "latin_T"],
  "coloringPageId": "page_animals_cat"
}
```

- `category` groups cards in the activity picker (FR-HOME-07): `letters`, `numbers`, `words`, `animals`, `birds`, `fruits`, later `vegetables`, `vehicles`.
- A word card has no stroke set of its own; tracing walks the stroke sets of `letters` in order on one board.
- A picture card has no stroke set, so the trace steps are hidden for it. Its coloring page is the same picture split into regions.
- Picture ids: `<category>_<name>` (`animals_cat`), checked by the validator; categories are `animals`, `birds`, `fruits`. Word ids (planned): `word_<locale>_<WORD>` and `word_<locale>_<WORD>`. A word is locale-bound, so the locale is part of the id (rule 8's script prefix becomes a locale prefix).

## Stroke set

Points normalised to 0–1, listed in the direction the child must draw. 12–40 points per stroke; resampled at runtime.

```json
{
  "id": "latin_A", "width": 1000, "height": 1000, "baseline": 0.85,
  "strokes": [
    {"order": 1, "points": [[0.50,0.10],[0.42,0.30],[0.34,0.50],[0.26,0.70],[0.18,0.88]]},
    {"order": 2, "points": [[0.50,0.10],[0.58,0.30],[0.66,0.50],[0.74,0.70],[0.82,0.88]]},
    {"order": 3, "points": [[0.30,0.60],[0.50,0.60],[0.70,0.60]]}
  ]
}
```

## Coloring page

Produced from an artist SVG by `tool/svg_to_page.dart`.

```json
{
  "id": "page_latin_A", "theme": "letters", "width": 1024, "height": 1024,
  "outlinePath": "M120 900 L512 120 ...",
  "regions": [
    {"id": "r1", "path": "M300 600 L512 200 ...", "targetColor": 1, "label": "letter"},
    {"id": "r2", "path": "M700 750 C ...",        "targetColor": 2, "label": "apple"}
  ],
  "palette": ["#E53935", "#43A047", "#1E88E5", "#FDD835", "#8E24AA"],
  "revealImage": "images/reveal/latin_A.webp"
}
```

## Game round data

```json
{"id":"balloon_pop","levels":[
  {"level":1,"targets":1,"distractors":2,"speed":40,"balloons":8},
  {"level":2,"targets":1,"distractors":4,"speed":60,"balloons":12},
  {"level":3,"targets":2,"distractors":5,"speed":80,"balloons":16}]}
```

Each game defines its own level keys; `id`, `roundsPerSession` (default 3) and a non-empty `levels` list are common. Shape names are circle, square, triangle, star, heart, diamond, oval, rectangle, pentagon and hexagon. Shape sorter (`shape_sorter.json`) uses `shapes` and `rotatedHoles` per level. Shadow match (`shadow_match.json`) uses `shapes`. Color sort (`color_sort.json`) uses `colors` (each `{"name": "light blue", "rgb": "#90CAF9"}`; the name is spoken), `items` (shapes the pieces take) and `itemsPerColor` (1–3, default 2). Size order (`size_order.json`) uses `count` (2–5 sizes), `shapes` (one is picked per round) and `minScale` (the smallest size as a fraction of the biggest, 0.3–1, default 0.4). Number train (`number_train.json`) uses `from` and `to` (0–20), `cars` (2–6; a run of that many numbers inside from..to) and `missing` (cars the child fills, default all; the rest are shown filled in). Count and drop (`count_drop.json`) uses `min` and `max` (the number to reach, 1–10), `spare` (extra items, default 2), `givenMin` and `givenMax` (items already in the basket, default 0), `items` (shapes) and an optional `take` block (`min` and `max`, the number left in the basket; `removeMin` and `removeMax`, the items to take out). A level with `take` plays "take away" in about half of its rounds: the basket starts too full and the child drags the extra items to a tray. $1 Picture memory (`picture_memory.json`, nature pack) uses the same engine: levels give only `pairs`, and a top-level `byGroup` gives `faces` (picture card ids) per card group; the game host merges the playing card's group into every level (`GameData.forGroup`), so animals match animals. Build a picture (`build_picture.json`) lists `pictures` once at the top, each a list of 2–6 parts `{"shape", "x", "y", "size", "rotate", "rgb"}` with x, y and size as fractions of the picture square and `rotate` in degrees; each level names its `pictures` and whether it is `guided` (slots outlined) or not (one grey shadow). A card lists the games it offers in `gameIds`; the Play step opens the first one that is implemented.

## Current content

`script_latin` ships seven drag games, `shape_sorter`, `shadow_match`, `color_sort`, `size_order`, `number_train`, `count_drop` and `build_picture`, and 26 uppercase cards (`latin_A`–`latin_Z`, world `abcForest`), each with a stroke set and a coloring page. There is no `voice_en` pack, no audio and no picture-word images: voice is text-to-speech (ADR-011), so the `names`, `sounds` and picture-word `audio`/`image` paths are placeholders. Lowercase, numbers, shapes and colors are not authored yet.

`nature` ships 30 picture cards in world `natureGarden`: animals (cat, dog, pig, bear, fish, frog, rabbit, mouse, lion, panda), birds (chick, owl, duck, parrot, penguin, robin, hen, swan, toucan, peacock) and fruits (apple, orange, strawberry, pear, grapes, watermelon, banana, cherries, pineapple, lemon), each with a coloring page, and `picture_memory`. The pack is generated: edit `tool/gen_pictures.dart` and run it, never the JSON by hand.

## Path data rules

Coloring-page paths (`outlinePath` and every region `path`) use **absolute `M L C Q Z` commands only**: no `H`/`V`, lowercase, arcs or `S`/`T`. Extra number pairs after `M` or `L` are read as implicit line-tos. Holes (the counter of O, P, R) are a second subpath wound in the opposite direction. Later regions in the list are drawn and hit-tested on top of earlier ones, so a region that overlaps another (such as the white counters in B and D) must come after it. The parser is `lib/core/coloring/svg_path_parser.dart`.

## Artist checklist for coloring pages

- One big bold-outlined item in the centre, simple related objects around it
- Outline 4–6 px at 1080p; every region closed
- No region smaller than a fingertip (≥ 44 × 44 px at 1024 base)
- One SVG path per region; outline as its own layer
- No text on the page

## Validator checks

- Every referenced file exists; ids unique; every card listed in a pack
- Strokes: ≥ 2 points, inside 0–1, orders contiguous from 1
- Pages: regions closed; area ≥ 44² px; `targetColor` exists in palette
- Audio: a card needs an `en` name entry; the file itself may be missing (warning only, since voice is TTS). A missing phonic clip is also a warning
- Games: `id` matches the file name, at least one level, shape names known, no duplicate shape in a level. Color sort: at least 2 colours with unique names and `#RRGGBB` values, `itemsPerColor` 1–3, at most 9 items per level. Size order: `count` 2–5, `minScale` 0.3–1. Number train: integers, 0–20, 2–6 cars that fit in from..to, `missing` 1 to cars. Count and drop: 1 ≤ min ≤ max ≤ 10, at most 9 items left to drag; `take` needs 1 ≤ min ≤ max, 1 ≤ removeMin ≤ removeMax and at most 9 items in the basket at the start. Memory cards: `pairs` 2–6, unique faces, at least `pairs` faces, each a known shape or one or two characters. Build a picture: known shapes, 2–6 parts, x, y and size inside 0–1, levels name known pictures. A `gameIds` entry with no data file is a warning (once per game)
- Card ids identical across locales so progress carries over
- `numericValue` consistent across scripts

The validator checks structure only. It does not check that a stroke set matches its page or a font. The unit tests additionally parse every page and confirm each region has a tappable area, and replay traces over every stroke set.

## Tools

| Tool | Purpose |
| --- | --- |
| `tool/validate_content.dart` | CI validator |
| `tool/svg_to_page.dart` | Artist SVG → page JSON (**not written yet**; pages are authored directly as JSON) |
| `tool/gen_pictures.dart` | Writes the `nature` pack (picture pages and cards) from shapes: smooth outlines, ellipses, polygons. A detail must sit fully inside the part under it or only touch its neighbours, since every region edge is drawn on top |
| `tool/stroke_editor/` | Small Flutter app: draw strokes over a font glyph, set order/direction, export JSON (**not written yet**) |
