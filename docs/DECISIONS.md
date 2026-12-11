# Architecture decision log

Record each significant decision. Newest at the bottom. Format: context → decision → consequences.

## ADR-001 — No backend

- **Context:** Kids app; privacy rules (Play Families, Apple Kids, COPPA); small team.
- **Decision:** All logic and data on device. No server, accounts or cloud sync.
- **Consequences:** Simpler compliance; backup is a parent-exported file; no cross-device sync.

## ADR-002 — Flutter single codebase for Android, iOS, Web

- **Decision:** Flutter with WASM web build; web is an offline PWA.
- **Consequences:** One UI; web storage can be cleared by the browser → backup reminder.

## ADR-003 — Riverpod + go_router + freezed + drift

- **Decision:** Code-generated Riverpod providers, typed go_router routes, freezed models, drift for SQLite (WASM on web).
- **Consequences:** build_runner in workflow; strong typing; easy testing via overrides.

## ADR-004 — Engines are pure Dart

- **Decision:** Tracing, coloring, drawing, drag logic have no Flutter widget imports.
- **Consequences:** Fast unit tests with recorded traces; painters live in the widget layer.

## ADR-005 — Content as data packs

- **Decision:** Cards, strokes, pages, game rounds are JSON in packs; validated in CI.
- **Consequences:** New letters/languages without code; need tooling (validator, svg_to_page, stroke editor).

## ADR-006 — Vector storage for artwork

- **Decision:** Save fills/strokes as JSON plus rendered PNG.
- **Consequences:** Exact undo, re-edit and replay; slightly more storage.

## ADR-007 — Voice language separate from alphabet

- **Decision:** Profile has `voiceLocale` and `alphabetPacks` from v1.0.
- **Consequences:** No migration needed when Bangla/Hindi arrive.

## ADR-008 — Flame only where needed

- **Decision:** Plain widgets for most games; Flame for physics/sprite games.
- **Consequences:** Smaller complexity; one shared GameHost contract.

## ADR-009 — Free for now (2026-12-10)

- **Context:** The product plan left monetisation open.
- **Decision:** v1.0 is free: no purchases, paywall or ads.
- **Consequences:** No purchase flows to build or review. One-time unlock or parent-gated packs can be revisited later.

## ADR-010 — English only for v1.0 (2026-12-10)

- **Decision:** Ship English only. Bangla stays a v1.x content pack.
- **Consequences:** ADR-007 still holds, so adding a language is assets only.

## ADR-011 — On-device text-to-speech for voice (2026-12-10)

- **Decision:** Use flutter_tts for all voice in v1. Recorded clips can be added later behind `AudioService`.
- **Consequences:** The content validator treats missing audio files as warnings. The audio paths in card JSON are placeholders. Letter sounds ("phonics") will sound rough with TTS.

## ADR-012 — Art is created in the repo (2026-12-10)

- **Decision:** Coloring pages and stroke sets are generated as data (SVG path JSON) in the repo rather than commissioned or licensed.
- **Consequences:** Art is simple and geometric. Pages use only absolute `M L C Q Z` paths so the engine and validator stay small. Stroke sets were not drawn over a font and need refitting.

## ADR-013 — A card's sticker is granted on free trace (2026-12-10)

- **Context:** FR-RWD-02 says a sticker per completed card, but Play (the last step) does not exist yet.
- **Decision:** Finishing free trace grants `sticker_<cardId>`, once, in the same transaction as the progress write.
- **Consequences:** Move the grant to the Play step (or the last built step) when games exist.

## ADR-014 — Parent gate state is in memory (2026-12-10)

- **Decision:** `ParentGateService` is a single app-wide instance that keeps the 5-minute fresh window in memory. *Update:* the 60 s lockout is now also saved in `app_meta` (key `gate_locked_until`) through `GateLockoutStore` and restored when the gate screen opens.
- **Consequences:** Restarting the app no longer clears a lockout; the pass window still resets, which is the safe direction. A failed save or load is ignored and the lockout then lasts until the app closes.

## ADR-015 — Hub navigation uses push; refresh is by invalidation (2026-12-10)

- **Decision:** Forward navigation uses `context.push`; finishing a step uses `context.go` to the hub. Recording a result invalidates the hub, picker and sticker providers.
- **Consequences:** A `go` replaces the stack, so a pending `push` future never completes. Never rely on code after `await context.push` to refresh state.

## ADR-016 — Artwork is stored in the database (2026-12-10)

- **Context:** `COLORING_DRAWING.md` described artwork files on native and IndexedDB blobs on web: two storage code paths.
- **Decision:** The `artworks` table holds the vector document (`data_json`) and a 256 px PNG preview (`thumb_png`). There is one coloring artwork per child per page, so reopening a page resumes it.
- **Consequences:** One implementation for every platform, and deleting a child cascades to their art. No full-size PNG is stored; render one from the vector data for export (FR-PAR-05). Revisit if drawings with many strokes make rows large.

## ADR-017 — Drag games: pure session + one host screen (2026-12-10)

- **Context:** FR-DRG/FR-GAM need a shared drag engine and a host (`GAMES.md`), but `GameDefinition.buildBoard` returning a `Widget` would pull Flutter into `lib/core`.
- **Decision:** `GameDefinition.buildRound(data, level, rng, board)` returns a pure-Dart `RoundSpec` (pieces, targets, match rule). `DragBoard` handles pointers, `GameSession` handles rounds, hints, difficulty and stars, and `features/game_host` paints any `RoundSpec`. Game rounds come from `games/<id>.json` in the pack. The hub's Play step opens the first of the card's `gameIds` that is registered in `GameRegistry`.
- **Consequences:** New drag games are a class, a registry entry and a JSON file; painting shape-like pieces is shared. A game with different visuals (images, counting) needs a painter hook. Letters list `shape_sorter` first as a stand-in until a letter game exists. A card's sticker is now granted on the first finished free trace or Play (not moved to Play only, so cards without a coloring page still reach it). The child's game level is not persisted yet.

## ADR-018 — Backup is one zip handed over by the platform (2026-12-10)

- **Context:** FR-BAK needs export and import, and the app has no backend (rule 1). Mobile and web have no shared way to write a file the parent can find.
- **Decision:** `BackupService` writes a zip (`manifest.json`, `data.json`, `artwork/<id>.png`) and the parent hands it over with `share_plus` (share sheet on mobile, download on web); `file_picker` reads one back. Both only act on a parent's tap behind the gate and make no network calls. Import parses everything first, then replaces all data in one transaction. The manifest carries the schema version; a newer one is refused (FR-BAK-02).
- **Consequences:** Two new dependencies (neither is a network client; `http` was already in the tree through audio). `last_backup_at` is only written once the share finished, so a cancelled share does not silence the web reminder. Restore replaces rather than merges. When the schema changes, old backups need a migration step in `import`. Not yet run on a real device.

## ADR-019 — Drawings are vector strokes in unit coordinates (2026-12-10)

- **Context:** The drawing pad has to look the same on every screen size, replay in order, redraw at export size and fit in the `artworks` table.
- **Decision:** A drawing is a list of strokes (brush, colour, width, points, per-point times, seed). Points and widths are fractions of the square canvas. The painter bakes finished strokes into a raster image for speed; saved data stays vector. Textures (glitter, chalk, crayon grain) come from a per-stroke seed. Mirror is a flag on the stroke, not a second stroke.
- **Consequences:** Parent export and thumbnails redraw from the data, so any resolution is sharp (`renderDrawingPng`). Rows grow with stroke count (about 1 KB per stroke); revisit if long drawings make rows large. Changing a brush's look later changes old drawings too, since only the recipe is saved. The 8th brush "stamp" also serves as the shape stamp tool.


## ADR-020 — Image-free drag games describe their looks; letters take turns (2026-12-10)

- **Context:** Shadow match, Color sort, Size order and Number train (FR-DRG-02) need targets that are not shape-sorter holes (silhouettes, buckets, outlines of different sizes, train cars), buckets that take several pieces, small pieces that still have a 72 dp touch area, and numerals. Every letter listed `shape_sorter` first, so a new game would never be reached.
- **Decision:** `RoundSpec.looks` maps a piece or target id to an `ItemLook` (shape, colour, drawn scale, numeral label, style: piece, hole, silhouette or bucket); the one painter draws any of them, and items without a look draw as before. Pieces placed in a bucket are drawn small, side by side, in drop order (`DragBoard.placedIdsOn`). `RoundSpec.decorations` draws things that are neither piece nor target (the engine, cars already filled in). A placed piece is never drawn bigger than its target. Shadow match reuses the shape sorter's layout and match rule. Colours and their spoken names live in `color_sort.json`. Letters rotate which drag game is listed first, in the order shape sorter, shadow match, color sort, size order, number train: A, F, K, P, U, Z shape sorter; B, G, L … shadow match; and so on.
- **Consequences:** No new art is needed. A game with pictures will still need a painter hook. A letter's Play step always opens the same game; a letter-based game should replace these stand-ins. The drawing pad's stamp shapes are now their own list (`stampShapes`), since `shapeColors` grew.
- **Later (same day):** Count and drop and Build a picture added three engine rules. A target has a `capacity` (default 1) and a full target is skipped on drop, so two wheels never share a slot. A round can finish before every piece is used (`completeAt`, for spare items) and start with pieces already placed (`initiallyPlaced`, count and drop's "add" level). A round can speak a prompt when it starts and choose what to say after a correct drop (the running count). A placed piece now takes its slot's size and turn, so shape sorter pieces turn into level 3's turned holes. Letters rotate over all seven drag games (A shape sorter … G build a picture, H shape sorter again).

## ADR-021 — Profiles are optional; child screens use a painted game look (2026-12-11)

- **Context:** First run sent the child to the parent gate before they could play, and the child screens looked like a plain app (flat Material buttons on pastel backgrounds). The owner asked for the app to look like a game and for profile setup to be optional.
- **Decision:** The play button calls `startPlay` (`features/profile_select/start_play.dart`): with no profile it creates a default child (`Buddy`, fox, preK) and makes it active; with one profile it makes that one active; both go straight to `/home`. Only two or more children see profile select. Profile select with an empty list shows a play button that does the same. Child screens share a small game kit in `lib/core/widgets`: `GameButton` (glossy face on a darker base that sinks when pressed, full touch area kept), `GameScene` (sky, sun or moon, drifting clouds, hills, drawn in code, so no art assets), `Bobbing`, `PopIn`, `StarCounter`, `ConfettiBurst` and `GameColors`. Looping motion runs only when `ambientMotionEnabled` is true and animations are not disabled; the child's `reduceMotion` setting now sets `disableAnimations` app-wide. Tests turn looping motion off in `test/flutter_test_config.dart` so `pumpAndSettle` settles.
- **Consequences:** FR-ONB-04 (parent-gated first-run setup) is replaced: a parent renames the default child or adds more in Parent Zone. The default child counts toward the limit of four. With one child the avatar is not tapped, so its nickname is not spoken at start. Activity tool bars (coloring, drawing) still use Material icon buttons, coloured by the new vibrant theme. Frame rate of the animated backgrounds is not measured on a device.
- **Later (same day):** Every child screen now uses the kit: the activity screens (meet, watch, trace, coloring, drawing, game host and memory cards, the picture confirm dialog) sit on a still `GameScene` (`animated: false`, no sun, never repaints) with their canvas on a `GameBoard`, and their tool buttons are `GameButton`s. Parent screens get a matching rounded theme. Kid guidance added: Doodle (`Mascot`, drawn in code, moods happy, cheer, sleepy) on splash, home, reward and the rest screen, speaking a hint when tapped and greeting the child on the map once per run; `PointingHand` on the next thing to press (the island before the first star, the next open step in the hub, the next card on the map). The letter picker became a level map: a winding road of stops instead of a grid.

## ADR-022 — Activity-first journey beside the letter hub; picture categories planned (2026-12-11)

- **Context:** The only way to an activity was letter first (island → letter → hub → step), and the hub's locks meant Color and Play opened only after earlier steps. The owner wants children to choose the activity first ("I want to color"), then the letter, and to keep going in that activity: A, then B, then C. They also want more than letters: words, animals, birds, fruits.
- **Decision:** Keep the letter-first hub and add a second path. An activities island on the home map opens `/activities` (the six steps as big buttons, names spoken) and `/activities/:step` (every card whose step has a screen, with that step's stars). Picking a card sets `activityJourneyProvider` (keep-alive) to the step; picking a card on a world map clears it. Every step screen's Next and the reward screen's Next call `afterStepRoute`: with a matching journey it opens the same step on the next card in world order (`stepRoute` skips cards without the step), after the last card the activity picker; otherwise the card's hub as before. No locks apply on the activity path; `UnlockPolicy` stays for the hub. Per-step stars come from `ProgressService.starsByCardForStep`.
- **Consequences:** One state flag decides where Next goes, so a stale journey could send a letter-first child onward; clearing it on every world-map pick covers the only way into the hub. The activity picker lists all cards flat; once more categories exist it needs a category row (FR-HOME-07). Words, animals, birds and fruits (FR-CNT) need a `picture` card type with a `category`, a `word` card type that traces its letters in turn, picture art and coloring pages; planned in `STATUS.md` → Next up, not built.

## ADR-023 — Picture cards: the coloring page is the picture (2026-12-11)

- **Context:** The owner wants animals, birds and fruits beside the letters (FR-CNT). The app has no image assets and no artist yet, child screens may not show words, and every card needed a script and tracing strokes.
- **Decision:** A new card type `picture` with a `category` (`animals`, `birds`, `fruits`) and no script; its id starts with the category (`animals_cat`). The card's coloring page is also its picture: `CardFace` draws the page fully coloured (`finishedPicture`, shared with magic reveal) wherever a letter would show its glyph (map stop, hub, Meet, picker tiles, category buttons), and `display` is only spoken. Picture cards live in a new world, `natureGarden`, in a new `nature` pack. Steps that need strokes (Watch, Dot trace, Free trace) are hidden for cards without a stroke set (`stepRoute`), and `UnlockPolicy` runs its "step n after n−1" rule over the steps a card has, so a picture card opens Meet and Color at once. The activity picker groups cards by `group` (`category`, or one derived from the type: `letters`, `numbers`…), shows a group row when more than one group has the activity, and the journey moves on within the group. The pictures are generated from shapes by `tool/gen_pictures.dart`; because every region edge is drawn on top, a detail must lie fully inside the part beneath it or only touch its neighbours.
- **Consequences:** No image files or decoders are needed and a picture always matches its coloring page. The art is simple and flat until an artist replaces it (the generator can be swapped for `tool/svg_to_page.dart` later without touching the app). Picture cards have no Play step yet, so they earn no sticker. A future `word` card type is sketched in `CONTENT_SPEC.md`.
- **Later (same day):** 12 more pictures bring each group to 10. Play for picture cards is the memory engine under a second id, `picture_memory`, whose file gives faces per card group (`byGroup`); `GameData.forGroup` merges the playing card's group into every level, and a memory card whose face is a card id draws that card's picture and speaks its name. Stickers show the card's face (`StickerBadge` takes the card), so a picture sticker shows the picture, not the word.

## ADR-024 — Word cards spell with letter cards and borrow a picture (2026-12-11)

- **Context:** The owner asked for words beside letters and pictures (FR-CNT-01). A word needs tracing, a picture and a coloring page, and the app has stroke sets only for single letters.
- **Decision:** A `word` card (category `words`, id `words_cat`) lists the letter cards it is spelled with (`letters`) and points at a picture card's coloring page, which is its picture and its Color step. `ContentRepository.traceSets` returns one stroke set per letter; `TraceController` traces them in turn on the same board, rebuilding the session after a 0.7 s pause, and saves once with the mean of the letters' accuracy and stars. A `WordStrip` above the board shows the letters, the current one raised. Watch was hidden for words at first (superseded by ADR-025); Meet shows the picture with the word under it and spells it on tap. Word cards sit on the ABC map after Z (order 101+), so the letter map leads on to them. The letters of a word are content being learnt, like a letter glyph, so showing them does not break the no-text rule.
- **Consequences:** No new strokes or art: a word works as soon as its letters and picture exist. Colouring through a word and through its picture card share the page. Words have no Play step yet. A word's letters are all uppercase until lowercase stroke sets exist.

## ADR-025 — Watch writes a word letter by letter (2026-12-11)

- **Context:** ADR-024 hid Watch for words because `StrokeAnimator` animates one stroke set. A child who traces CAT letter by letter should first see it written that way (FR-TRC-02, FR-CNT-01).
- **Decision:** A pure-Dart `WordAnimator` (`lib/core/tracing/word_animator.dart`) runs one `StrokeAnimator` per letter in turn, with a 0.7 s rest after each letter in which that letter stays finished on the board, the same pause as tracing. The Watch screen builds it from `ContentRepository.traceSets`, so a single letter is a one-letter word and behaves exactly as before. For a word the trace step's `WordStrip` sits above the board, and each letter's name is spoken as the hand starts it; single letters stay silent, as before. Replay starts from the first letter.
- **Consequences:** Every card that can be traced now has Watch, so `stepRoute` no longer special-cases words. The board shows one letter at a time, never the whole word; showing the word's letters side by side would need a layout for several glyphs on one board.

## ADR-026 — Home is a grid of big tiles (2026-12-11)

- **Context:** The floating islands were stacked in one column, looked alike, and their icons (a forest for letters, a grid for activities) did not say what was inside. Doodle overlapped the last island. The owner picked big tile cards over a winding path or polished islands.
- **Decision:** `HomeMapScreen` shows one candy tile (`GameButton`) per world that has content, then the activity-first tile and the drawing pad, two a row on phones and up to four on tablets. Each tile previews its content from data: up to three cards, one per group when the world has three or more groups (a cat, a chick, an apple), otherwise the first cards (A B C). The activity tile shows four step icons; the drawing tile a brush over paint blobs. No words. Tiles appear together once the worlds have loaded. Sticker book, gallery, Doodle and the grown-ups lock share the bottom row. The tile keys stay `island_<world>`, `island_activities` and `draw_button`.
- **Consequences:** Seeing content on the tile lets a child pick without knowing what an icon means. A world without content still has no tile. The footprint path (FR-HOME-02) would need another layout.

## ADR-027 — Animals and birds have eyebrows, not eyes (2026-12-11)

- **Context:** The owner asked that pictures of animals and birds have no eyes so the app suits Islamic regions, with a minimal eyebrow shape instead.
- **Decision:** In `tool/gen_pictures.dart` every eye and pupil is replaced by `brow()`, a thin arc along the top of where the eye was, as a `Part.detail`: it goes into the page's `outlinePath`, so the outline stroke draws it as one dark line, and it is not a region. Palette colours that only eyes used are dropped and targets renumbered, so colour by number never shows a swatch with nothing to fill. Fruits are unchanged.
- **Consequences:** Brows are never coloured and need no 44 × 44 tap target. Region ids on the 20 animal and bird pages changed, so artwork saved from those pages before this change would not reload its fills (nothing has shipped). Doodle, the sun and other app art still have eyes.

## ADR-028 — Word cards play word to picture (2026-12-11)

- **Context:** Word cards had no Play step (ADR-024). A game that asks the child to read a word and find its picture uses the words and pictures already there.
- **Decision:** `WordPictureGame` (`lib/core/games/word_picture.dart`, id `word_picture`) is a tap game in the game host. A round shows a word card's letters at the top and speaks the word; below are 2, 3 or 4 pictures (by level), the word's own and others from `word_picture.json`'s `pairs`. A wrong picture says its own name, fades and counts as a miss; after a second miss the right one glows; the right one says the word and ends the round. Three rounds a session, the usual level and star rules. `tool/gen_pictures.dart` writes the pairs from its `words` list and gives every word card `gameIds: ["word_picture"]`.
- **Consequences:** A new word joins the game by being added to the generator's word list. Rounds pick a word at random, so the card being played is not always the first word shown.

## ADR-029 — Child screens follow the age band (2026-12-11)

- **Context:** The age band (2–3, 3–4, 4–6) changed only tracing tolerance, arrows and the games' starting level; every child saw the same screens. The owner asked for bigger targets for toddlers, content filtered by age, and a look and feel by age.
- **Decision:** A pure-Dart `AgeRules` (`lib/core/progress/age_rules.dart`, from the parent's difficulty override or the child's band; 3–4 when no child is active) decides:
  - **Content:** word cards (and so word games) only for 4–6; free trace only for 4–6, so younger children trace with dots; for 2–3 the pictures world comes first. `availableWorlds`, `worldCards`, `allCards`, `stepRoute`/`availableSteps`, the activity menu and the activity journey all apply it. The unlock order runs over the steps a child has, so a hidden step never blocks the next.
  - **Size:** `AgeLook`, set in the app builder, carries a scale (1.2 for 2–3, else 1). `GameScene` lays its child out on a smaller logical canvas and scales it up (`AgeScaled`), so every button, card and gap grows and hit testing follows, with no per-screen sizes. The drawing and coloring canvases opt out (`scaleForAge: false`) so their pictures keep screen resolution.
  - **Feel:** `Bobbing` multiplies its motion by `AgeLook.motion` (1.4, 1, 0.5); on home, 2–3 hears Doodle's hint again after 15 s without a touch, at most three times.
- **Consequences:** One place to tune ages. A 3–4 child who had stars on a word or on free trace keeps them but no longer sees those cards or steps until the parent moves the band or sets a difficulty override. Fewer items fit on a toddler's screen; layouts that use `LayoutBuilder` adjust, fixed-size rows may need checking on small phones.

## ADR-030 — Picture sort, a second Play game for picture cards (2026-12-11)

- **Context:** Picture cards had one Play game, picture memory. FR-CNT-04 asks for a colour-sort game with fruits, and the drag games only drew coloured shapes.
- **Decision:** `PictureSortGame` (`picture_sort`) reuses colour sort's buckets and drop rules; its pieces are picture cards. `ItemLook.picture` names a card, and the drag painter draws that card's finished picture on a white disc (`CardPicture`, the cache `CardFace` already used, now public). `games/picture_sort.json` lists colours with the pictures of each (generated from `sortColors` in `tool/gen_pictures.dart`); a level gives how many colours (2 → 3 → 4) and pictures per colour. Picture cards take turns: odd cards list `picture_memory` first, even cards `picture_sort`, the same data-only rotation the letters use.
- **Consequences:** A picture without a clear main colour (the dog, the panda) never appears in the sort, and the card it belongs to may sort other pictures. Missing art draws the plain disc. Any drag game can now show pictures on its pieces.

## ADR-031 — Letter to picture on the word-to-picture board (2026-12-11)

- **Context:** Letters' Play step opened stand-in drag games about shapes and colours, and Letter to picture (FR-DRG-02) waited for picture art. There are now 50 pictures.
- **Decision:** `letter_picture` is `WordPictureGame` with another id and data: pairs of a letter card and a picture whose name starts with it, generated from the pictures. Two engine changes serve both games: the host passes the card being played (`GameData.forCard` adds `card` to every level) and a card with pairs is asked every round, so B asks for B and CAT asks for CAT; and the other pictures come only from other words or letters, so no second right answer appears. The 16 letters with pictures list `letter_picture` first in `gameIds`; Q and Y now lead with size order and build a picture so every drag game is still the first game of some letter.
- **Consequences:** (Later: ADR-032 adds pictures for I–Y and makes Play take turns, so the drag games stay reachable.) A letter with one picture (A: apple) asks for the same picture each round, with different pictures beside it. Letters without pictures (I, J, K, N, Q, U, V, X, Y, Z) keep the drag games until pictures exist for them. Spoken prompts say the letter name; letter sounds need recorded audio. The lowercase level is not built.

## ADR-032 — Play takes turns through a card's games (2026-12-11)

- **Context:** Play opened the first implemented game a card lists. Once every letter listed letter to picture first, the seven drag games and memory cards would never open.
- **Decision:** The game host counts how often the child finished Play on the card (`card_progress.attempts`, read through `ProgressService.timesDone`) and opens game number count mod n of the card's implemented games. A first visit opens the first game, so a card's order in `gameIds` still decides what comes first. Eight pictures were added (ice cream, jellyfish, kite, nest, umbrella, van, xylophone, yo-yo; a new `things` group) so 24 letters have letter to picture first; Q and Z still start with drag games. (Later: a zebra gives Z the game too; only Q starts with drag games.)
- **Consequences:** Play changes every visit, which suits a step the child repeats. Game levels stay per game, so each resumes where it was. Tests that need a particular game seed the play count (`playedBefore` in `game_host_test.dart`). The hub only asks whether any game exists, as before.

## ADR-033 — Odd one out on the word-to-picture board (2026-12-11)

- **Context:** FR-GAM-01 asks for 8 mini-games; only memory cards existed. Odd one out needs pictures from known groups, which now exist (animals, birds, fruits, vegetables, vehicles).
- **Decision:** `OddOneOutGame` deals a `WordPictureRound` whose `prompt` is a spoken question ("Which one is different?"). With a prompt, the board shows a speaker instead of the word (a tap asks again), and the right picture says its own name. Taps, fading, the hint glow, stars and levels are the word-to-picture ones. The data (`groups`, `near`) is generated from the pictures. The things group is left out because it is not a group a child knows. Picture cards take turns through picture memory, picture sort and odd one out; neighbouring cards start on different games.
- **Consequences:** No new board widget or controller path. The question is English text-to-speech like every other prompt until recorded audio exists. Rounds are not timed.

## ADR-034 — Missing letter on the word-to-picture board (2026-12-11)

- **Context:** FR-GAM-01's third mini-game. Missing letter shows A _ C and asks for B: the same tap-the-right-one round as word to picture, with a different top row.
- **Decision:** `WordPictureRound` gets an optional `sequence` (card ids with one null). The board then shows those letters on tiles with an empty gold-rimmed slot, which the answer fills when the round is done. The host speaks the run with "..." for the gap ("A, ..., C"). `MissingLetterGame` reads `sequence` (A to Z, data in the script_latin pack). Played from a letter, that letter is the gap, and the run stays inside the alphabet. Choices are letters outside the run. Every letter lists it second in `gameIds`, so with Play taking turns (ADR-032) it is the second game a letter plays.
- **Consequences:** No new board or controller path; three games now share the word-to-picture board. The pause is whatever the text-to-speech engine makes of "..."; recorded audio would do better. Lowercase and numbers can reuse the game with their own sequences once that content exists.

## ADR-035 — Release target: v1.0 on Google Play by 2027-02-28 (2026-12-11)

- **Context:** The roadmap gave weeks, not dates, and no phase gate has been passed. The owner asked for a release target and chose one public release with no early test track.
- **Decision:** v1.0 goes public on Google Play by 2027-02-28 and is submitted by 2027-02-14. It ships on Android only; iOS and the offline web PWA (roadmap phase 2) come after launch. A closed test track is still used from 2027-01-17 for the Families policy check. Weekly milestones are in ROADMAP.md.
- **Consequences:** About 11 weeks for 5 mini-games, numbers, lowercase, two worlds, recorded voice, device testing and a playtest. If a milestone slips by more than a week, scope is cut (Shapes and Colors worlds and some coloring pages first) instead of moving the date.

## ADR-036 — Numbers 0–20 generated from digit strokes (2026-12-11)

- **Context:** Numbers 0–20 are the first release milestone (ADR-035). Stroke sets were hand-typed coordinates and there is no stroke editor yet.
- **Decision:** `tool/gen_numbers.dart` describes each digit 0–9 as lines and ellipse arcs on the 0–1 square and writes its stroke set. Numbers 10–20 get no stroke set: like word cards they list their digits in `letters`, and tracing walks them in order. Coloring pages come from the same strokes: each stroke becomes a band with round caps, the union is found on a 2 px grid, and only its outer edge and holes are written (holes wound the other way, so the non-zero fill keeps them open). One region per digit plus the ground. Cards are `latin_0`–`latin_20` (type `number`, `numericValue`, world `beach123`). Play takes turns through missing number (the missing-letter game with id `missing_number` and a 0–20 sequence), count and drop, and number train. Number cards need no picture word (validator).
- **Consequences:** The beach world appears on the home map, so the home map has five tiles and the activities tile can sit below the fold on small phones. Digit shapes are simple school-style forms, not a font; they should be checked against the tracing font when strokes are refitted (FR-TRC-11). Native digits (FR-LOC-03) can link by `numericValue` later.

## ADR-037 — Balloon pop with widgets, not Flame (2026-12-11)

- **Context:** GAMES.md planned balloon pop on Flame. Flame is not a dependency yet, and the game needs only balloons moving on a loop and a hit test.
- **Decision:** `BalloonPopRound` is pure Dart: each balloon's place is a function of time (it rises at its own speed, sways a little and comes back in at the bottom), and `hit` finds the balloon under a touch. `BalloonBoardView` runs a ticker, paints with a `CustomPainter` repainted by the clock (not by Riverpod state) and passes touches to `GameHostController.tapBalloon`. Balloons sit in lanes across the width, are at least 72 dp wide and never leave for good, so there is no time pressure. Data (`pools`, per-level `balloons`, `targets`, `speed`) is in the script_latin pack. Letters play it third; numbers take turns through it.
- **Consequences:** No new package. The ticker runs while the board is shown, and pauses with `TickerMode` when the route is covered. The ≥ 55 fps check on the low-end device still applies. Flame stays an option for games that need physics.

## ADR-038 — Bubble count (2026-12-11)

- **Context:** FR-GAM-01's fifth mini-game: "pop, then tap how many". Numbers 0–20 now exist to choose from.
- **Decision:** `BubbleCountRound` (pure Dart) holds still bubbles laid out in a nudged grid that never overlaps and stays above a row of number tiles. Each pop says the count so far ("1", "2", "3"), so popping is counting aloud; popping is never wrong and is not scored. When the last bubble pops the host asks "How many?" and the numbers wake up; choosing is scored like word to picture (a wrong number fades, the second miss glows the right one). Choices are the answer and its neighbours, never 0. Played from a number 1–10 that many bubbles show; other numbers use the level's range. Numbers take turns through it.
- **Consequences:** No motion, so no ticker. Prompts are English text-to-speech until recorded audio exists.

## ADR-039 — Dot-to-dot by touching dots in order (2026-12-11)

- **Context:** FR-GAM-01's sixth mini-game, "connect 1–20". Dragging a line from dot to dot is hard for 2–4 year olds and adds a gesture.
- **Decision:** The child touches the dots in order; each right touch says the number and draws the line to it, and the last closes the shape, fills it with colour and says its name; the round ends after a short look (1.2 s). A touch counts for the next dot if it is within 40 dp, before any nearer dot, so a crowded shape never punishes a near miss; another dot is a miss and flashes red; joined dots are ignored. Level 1 rings the next dot; the others ring it after the second miss. Twelve shapes (diamond, house, boat, kite, crown; star, fish; heart, sun, tree, rocket, flower) with 4–18 dots, at least 30 dp apart on a small phone. Numbers take turns through it.
- **Consequences:** Pure-Dart round, plain painter, no ticker. Dots are drawn small (28 dp) but touch generously; a playtest should confirm the numbers are readable on a phone.

## ADR-040 — Feed the monster on the drag board (2026-12-11)

- **Context:** FR-GAM-01's seventh mini-game. GAMES.md says "letter sounds", but there are no recorded sounds yet (voice is text-to-speech, ADR-011).
- **Decision:** A drag game on the shared board. The monster is one target (a new `monster` shape with horns and a wide mouth as decorations, and no eyes, like the pictures) with a new `LookStyle.mouth`: what is dropped on it is eaten, not drawn. A bib on its chest shows the called letter or number, which is also spoken; "Yum!" follows each right cookie. Cookies are circles with the character on them (`labels` in the data, so the engine needs no card lookup). Wrong cookies have no target: the drop bounces back and counts as a miss, and the round ends when the right ones are eaten (`completeAt`). Letters play it fourth; numbers take turns through it. The shared drag-game test now allows decoys in rounds that end early.
- **Consequences:** It asks for letter names until letter sounds are recorded; then the prompt should become the sound. Sound safari, the last of the eight, waits for those recordings too.

## ADR-041 — Lowercase a–z generated from strokes (2026-12-11)

- **Context:** Lowercase a–z is a launch milestone (ADR-035). There is still no stroke editor, and the numbers showed that lines and arcs on the 0–1 square give clean stroke sets and pages (ADR-036).
- **Decision:** `tool/gen_lowercase.dart` writes each letter in school print as lines and ellipse arcs: small letters between 0.4 and the baseline 0.85, ascenders to 0.1, descenders to 0.98. Strokes follow the taught order and direction (a: round, then down; b: down, then round; h, m, n, r: down, then each arch from the stem). The dots of i and j are a last one-point stroke with `isDot`. Points are spaced evenly, 12–40 per stroke. Pages use the number pages' outline code, now shared in `tool/glyph_outline.dart`. The letter is scaled to fill the page above the ground, so small letters are not tiny; the line width stays the same in pixels. Cards are `latin_lower_a`–`latin_lower_z` (not `latin_a`, which collides with `latin_A` on file systems that ignore case). They have type `letterLower`, world `abcForest` and order 27–52. Each copies the name, sound, picture words and games of its uppercase card. They stay in the `letters` group, so the picker and the ABC world show A–Z, then a–z, then the words.
- **Consequences:** No Dart change in the app. The letters group now holds 52 cards. Letter games (letter to picture, missing letter, balloon pop) have no lowercase pools yet. Played from a lowercase card, they deal an uppercase round as if the card were not in their lists. A lowercase level (FR-DRG-02) can add pools later. The name clip is the uppercase one, since the letter name is the same. The shapes are not a font, so they should be checked against the tracing font when strokes are refitted (FR-TRC-11).

## ADR-042 — Shapes world (2026-12-11)

- **Context:** FR-TRC-11 asks for 12 traceable shapes, and the roadmap puts the Shapes world in the 2027-01-10 milestone. The drag games and memory cards already know ten shapes (`shapeColors`), but no shape cards existed, so those games were stand-ins on the letters' Play step. A shape card face must not show its name (hard rule 2).
- **Decision:** `tool/gen_shapes.dart` (modelled on `gen_numbers.dart`) writes 12 shape cards into `script_latin`: the ten the games know (circle, square, triangle, star, heart, diamond, oval, rectangle, pentagon, hexagon) plus a crescent (a moon every child knows, the only shape with an inside curve) and a cross (a plus sign, two straight strokes: the easiest to trace). Octagon and arrow were left out: an octagon is hard to tell from a circle or hexagon at this age, and an arrow is a sign more than a shape. Cards are `shapes_<name>`, type `shape`, world `shapeMountain`, order 1–12, with no script (a shape is the same in every script; the validator takes `shapes_` as their prefix and asks for no picture word). Strokes are traced the way a child draws: every closed shape is one stroke starting at the top and going anticlockwise like the circle (square and rectangle from the top left corner: one stroke keeps the corners joined and matches the other polygons, where four separate sides would mean three extra lifts and four start points), the star is the five-line star drawn without lifting, the heart is two halves from the dip down to the point, and the cross is down then across. The coloring page is the solid shape as one region (its exact outline, not a band around a stroke), in its `shapeColors` colour (crescent amber, cross cyan), plus the ground. `showsPicture` now includes shape cards, so `CardFace`, tiles, the category button, stickers and the home tile draw the shape from its page. Play takes turns through shape sorter, shadow match, memory cards, size order and build a picture, each card starting one game further on.
- **Consequences:** Shape Mountain appears on the home map (six tiles), and shapes appear as a group in the activity picker. The traced star (five lines) and the coloured star (the outline) differ on purpose. The shape games still pick their own shapes per level rather than the card's shape; crescent and cross are not in `shapePath`, so the games do not use them. The pages carry a ground bar like the number pages, which also shows on the card face. 2–3 year olds could see shapes first (STATUS next-up 8); not done here.

## ADR-043 — Colors world (2026-12-11)

- **Context:** The roadmap puts the Colors world in the 2027-01-10 milestone, and PRODUCT_PLAN lists Color Lake's ten colours. `CardType.color`, the `colors` group and the `colorLake` world already existed, but no colour cards did, so color sort and picture sort had no colour behind them. A colour card face must not show the colour's name (hard rule 2), and colours are not traced.
- **Decision:** `tool/gen_colors.dart` writes 10 colour cards into `script_latin`: red, blue, yellow, green, orange, purple, pink, brown, black and white, the colours a 2–6 year old learns first and the basic ten of the kid palette (sky blue and lime are shades, not new colour words). Cards are `colors_<name>`, type `color`, world `colorLake`, order 1–10, with no script (the validator takes `colors_` as their prefix, asks for a coloring page and no picture word, and refuses a stroke set or `letters`). With no stroke set, the hub and the activity menu already skip Watch and both traces (the picture-card path, ADR-023). Each page is a thing famously of that colour, built from simple shapes like the picture pages (helpers imported from `gen_pictures.dart`): a red apple, a blue whale on the sea, a yellow sun, a green leaf, an orange carrot, purple grapes, a pink pig, a brown bear, a black cat and a white snowman. The snowman stands on a pale blue sky region so it shows on the white page; the others stand on the grass bar of the number and shape pages, or the sea. The main colour is the kid palette's value and first in the page palette. `isColor` joins `showsPicture` (and a new `facesOnWhite` for the sticker, group button and memory card), so the face is the finished page. Play takes turns through color sort, picture sort and a new colour memory (`color_memory`, memory cards with the colour cards as faces; a match says "Red"), each card starting one further on. Played from a colour card, color sort's levels 1 and 2 (`withCard`) swap that colour in for one of theirs from `cardColors`, and picture sort always deals the colour whose `card` it is; picture sort gains blue (truck, fish, van), pink (pig, ice cream), brown (bear, owl, potato, nest), black (toucan, penguin) and white (swan, duck).
- **Consequences:** Color Lake appears on the home map (seven tiles), and colours appear as a group in the activity picker. Some pictures repeat nature-pack subjects (apple, carrot, grapes, pig, bear) in a simpler drawing. Animals have brows, no eyes (ADR-026), so the black cat is a silhouette. Color sort's level 3 stays shades of blue for every colour. The penguin counts as black and the van and fish as blue (they are light blue); a playtest should check children agree. Colour names are text-to-speech until recorded (`audio/colors/<name>.m4a`). With 154 pages, FR-COL-10's 60 is met by generated pages; artist pages would replace some later.

## ADR-044 — Lowercase cards play lowercase rounds (2026-12-11)

- **Context:** Lowercase a–z (ADR-041) copied the capitals' games, but those games only knew capitals, so a small letter dealt an uppercase round.
- **Decision:** Data, plus two small engine changes. Balloon pop and feed the monster get a `lowercase` pool (feed the monster also gets `labels` for a–z). Missing letter accepts named `sequences` (`upper`, `lower`) and plays the one that holds the card, so small letters never mix with capitals. Letter to picture gets an `alias` map (`latin_lower_b` → `latin_B`): a small letter plays its capital's pairs but shows itself. Adding lowercase pairs instead would have let frog (f) appear as a wrong answer beside fish (F). Letters with no pictures (Q) get no alias and deal a random round, as Q does.
- **Consequences:** `tool/gen_pictures.dart` writes the alias map. The validator checks every sequence and that each alias names a letter with pairs.

## ADR-045 — Generated background music that ducks under the voice (2026-12-11)

- **Context:** FR-AUD-02 (Must): music ducks to 20% under the voice. UX_GUIDELINES asks for low music per world. There was no music, no budget for a composer yet, and no licensed tracks; voice is text-to-speech (ADR-011).
- **Decision:** `tool/gen_music.dart` writes seven original loops (home, one per world, art): a soft music-box melody over a slow bass on a major pentatonic scale, 8 bars, seamless (note tails wrap to the start), 16 kHz mono WAV, about 0.7 MB each (4.7 MB in all, within NFR-04). `MusicDirector` (pure Dart) picks the track from the route (world and card screens play their world's tune; menus the home tune; colouring and drawing the art tune; splash, profile select, gate, rest screen and Parent Zone are silent), keeps one track going while the child stays in a world, and sets the volume to level × 0.5, × 0.2 while speaking. `TtsAudioService` reports start and end of speech (ducking at once on `speak`, restoring on completion, cancel or error). The level is the existing per-child `musicVolume`; Parent Zone has a Music switch. just_audio plays only on Android, iOS and web; elsewhere (desktop hosts where tests run) a silent player stands in, because just_audio has no backend there.
- **Consequences:** Nobody has listened to the loops on a device; a playtest should check they are pleasant and quiet enough, and they can be replaced by recorded music with the same file names. Sound effects (`sfxVolume`) and the voice queue are still to do.

## ADR-046 — Footprint path to the next activity (2026-12-11)

- **Context:** FR-HOME-02 (Should): a footprint path on the home map to the next suggested activity, the first unfinished step of the lowest-order card. A child who cannot read needs one obvious "do this next" without opening a world and a hub first. Picture and colour cards have no trace steps (shapes and words do), 2–3 sees pictures first and 3–4 has no free trace (ADR-029), and the first-time pointing hand already sat on the first tile.
- **Decision:** `suggestNextActivity` (pure, in `features/home_map/next_activity.dart`) walks the cards in map order: worlds as the home map shows them (`AgeRules.orderWorlds`, so pictures lead for 2–3), each world's cards by `order`, only cards the child sees (no words below 4–6). For each card it takes the steps in teaching order and returns the first one not done that the card has for this child (`stepRoute`: no tracing without strokes, no free trace below 4–6, no Color without a page, no Play without a game); null when everything is done. That step is always open in the hub (every earlier step is done, FR-HOME-04), so "unlock all" changes nothing. `nextActivityProvider` feeds it from the per-step stars, which `saveCompletion` and `recordStepDone` already invalidate. On the home map the world tile is a `CompositedTransformTarget`; `FootprintTrail` follows it (so it scrolls and pops in with the tile) and draws 3–6 paw prints in the step's colour, white-rimmed, along the gap under the tile to an 80 dp round white paw button on the tile's bottom-right corner, with a badge showing the card (A, the cat). The prints step in one by one and the button breathes; both stand still with reduce motion. A tap clears the activity journey (letter-first, like a world-map pick) and pushes the step's route. Nothing is shown when nothing is left. The trail replaces the first-time pointing hand.
- **Consequences:** The suggestion always starts at the first world, so a child who skips around is pulled back to the earliest gap; a later "continue where you left off" would need the activity log. No glow round the tile: a blur redrawn every frame is too costly on low-end phones. The trail runs in the 20 dp gap under the tile, so it can be partly hidden when the tile is in the last visible row. Not tried on a device.

## ADR-048 — Daily gift (2026-12-11)

- **Context:** FR-RWD-04 (Should): a daily gift once per day; the second open is blocked. The `rewards` table already had a nullable `last_daily_gift` column (schema v1) that nothing wrote. Stickers are tied to cards (ADR-013), so a sticker would either be one the child could still earn or one with no card behind it.
- **Decision:** The gift is 3 stars, no sticker: stars are what the child already collects on the home map, and the sticker book stays a record of finished cards. `ProgressService.openDailyGift(profileId)` adds the stars to total and spendable and writes the local calendar day (`yyyyMMdd` int) to `rewards.last_daily_gift` in one transaction (`ProgressDao.openDailyGift`); if the stored day is today it returns null and writes nothing. No schema change; the day travels in backups with the rewards row. `ProgressService` takes an injectable clock. On the home map a self-contained `DailyGiftButton` (80 dp present, bobbing) sits beside the avatar in the header while `dailyGiftReadyProvider` is true; a tap wiggles it, bursts it into three stars, speaks the praise through `audioServiceProvider` (so the voice setting and music ducking apply), then reloads the provider and the star count. Any read or write failure is logged and the gift simply does not show.
- **Consequences:** The day is the device's local date, so changing the clock or time zone can give a second gift; that is accepted for a few stars. A child who keeps the home map open over midnight sees the new gift only when the map reloads. Not tried on a device.

## ADR-047 — Trace inks saved per child (2026-12-11)

- **Context:** FR-TRC-09 (Should): five trace brushes, the choice kept per profile. The trace line was one green stroke, redrawn in full on every pointer event. `ProfileSettings` already had `traceBrush` (a `BrushType`, default crayon) that nothing used. The drawing pad's brushes (ADR-019) rebuild their texture from the whole stroke each paint, which is fine for a baked drawing but not for a line that grows at pointer rate.
- **Decision:** Five inks reuse the `BrushType` names: crayon (default, pale wax grain), marker (felt-tip sheen), rainbow (12 hue bands along the line), glitter (coloured sparkles) and neon (glow, core, bright centre). `TraceInkRenderer` (`lib/core/tracing/trace_ink.dart`, `dart:ui` only, like `brush_renderer.dart`) keeps per stroke a `Path`, rainbow band paths and texture points in flat float lists, adds only the points that arrived since the last frame, and draws each frame with a few `drawPath` calls plus one `drawRawPoints` per speck colour; textures use a fixed seed per stroke, so they do not shimmer. The controller owns the renderer so its cache outlives the painter. On the trace screen a round 72 dp button top-right shows a swatch of the current ink; it opens a dimmed overlay with five 88 dp swatch buttons (current one yellow, no text); tapping one switches the ink, speaks its name, closes the overlay and saves `traceBrush` through `ProfileRepository.updateSettings` (retried once, else kept in memory for the session) after refreshing `activeProfileProvider`. Tapping the dimmed area closes it unchanged; no idle hint runs while it is open. The next trace screen starts with the saved ink. Settings JSON without `traceBrush` reads as crayon, and an unknown value (a backup from a newer version) also reads as crayon (`unknownEnumValue`). Scoring reads the session, never the ink.
- **Consequences:** No schema change; the choice travels in backups inside the settings JSON. The ink is not in Parent Zone. A very long scribble keeps adding texture points (a few per 10 px), which is still one draw call per colour. Frame rate on the reference low-end device is not measured.

## ADR-049 — Generated sound effects for game feedback (2026-12-11)

- **Context:** UX_GUIDELINES lists an SFX library (pop, sparkle, boing, snap, cheer, click), and `ProfileSettings.sfxVolume` existed unused. Games gave right/wrong feedback by voice and animation only.
- **Decision:** `tool/gen_sfx.dart` synthesises the six effects (22 kHz mono WAV, 120 KB in all) so they are original. `SfxService` plays them at the child's `sfxVolume` × 0.6; just_audio on Android, iOS and web, one player per effect rewound on each play; silent on desktop hosts, like the music (ADR-045). The game host plays snap for a right drop, pop for a balloon or bubble, sparkle for a right match, picture, count or finished dot-to-dot, click for each right dot, and boing for any miss; the reward screen cheers. The miss sound is a soft spring, never a buzzer, so a wrong try is not scolded.
- **Consequences:** Effects are not ducked under the voice; they are short and placed before the spoken word. Every GameButton press clicks through a `ButtonSound` the app puts above all screens (an InheritedWidget, so the button needs no provider and widgets built without it stay silent). Nobody has heard them on a device; they can be replaced by recorded effects with the same file names. Parent Zone has a Sound effects switch per child (it sets `sfxVolume` to 0 or back to 1).

## ADR-050 — Trace from memory (2026-12-11)

- **Context:** FR-TRC-06 (Could) asks for a memory mode whose hint flashes for 1 s. `TraceMode.memory` existed unused. Adding a seventh `StepType` would change the hub row, the unlock order, the activity menu, the progress report and the footprint trail (ADR-046) for every child.
- **Decision:** Memory trace is an optional extra round, not a step. After free trace the reward screen shows 4–6 children (the only band with free trace, ADR-029) an 80 dp head-icon button above Next that opens `/card/<id>/trace?mode=memory`; Next is unchanged. The trace screen shows the letter while a hand writes it (pure `MemoryTrace` timeline over `StrokeAnimator`, 400 px/s, then 0.8 s hold; touches ignored meanwhile), then hides it. The child writes on a blank board that shows only the next stroke's start dot, unnumbered, because a touch still has to begin there. An 80 dp bulb button (bottom-left) shows the guide for exactly 1 s. Scoring is free-trace scoring with 3 % of glyph height more tolerance (kinder 8 %, like preK with a guide), since nothing on the board shows the path; the warm off-path band is not drawn. The result goes through `saveCompletion` as `StepType.freeTrace`, so the best result is kept and nothing else moves.
- **Consequences:** Step order, unlocks, `availableSteps` and `suggestNextActivity` are untouched. The parent report and activity log cannot tell a memory round from a free trace, and hint use is neither counted nor costs stars. The start dot gives away where each stroke begins. Word cards work letter by letter, each with its own show. Nobody has tried it on a device.

## ADR-051 — Tracing sheets as PDF, made on device (2026-12-11)

- **Context:** FR-PAR-06 asks for printable tracing sheets generated on the device. ARCHITECTURE listed `pdf` and `printing` for v1.x. `printing` depends on `http` (its `networkImage` helper fetches images), which the no-network rule and the definition of done forbid; its print dialog is the only thing it would add.
- **Decision:** Only `pdf` (pure Dart; its dependencies archive, barcode, bidi, crypto, image, path_parsing, vector_math, xml and qr open no sockets) is added. `lib/core/print/` is pure: `tracingSheetGlyphs` takes the cards of one type that have a single stroke set from `ContentRepository`; `layoutTracingSheets` turns them into marks (lines, discs, arrowheads, header text) in points; `buildTracingSheetPdf` draws those marks with the low-level `pdf` graphics and the built-in Helvetica. A row is one card on top (0.1), dashed mid (0.4, not for shapes) and base (0.85) lines: a dark dashed model with a dot at each stroke start and a solid arrow beside the first stroke, copies whose dashes fade from 45% to 82% grey, then an empty slot. Dashes are cut in the layout, not with a PDF dash pattern, so tests can check them. `pdf` writes the file in a background isolate on Android and iOS and in slices on the web, so no extra `compute` is needed. Parent Zone → Print tracing sheets hands the bytes to `BackupFiles.save` (the share sheet / download used by backup and picture export), behind the gate.
- **Consequences:** The parent prints from the share sheet (Android and iOS offer Print there; on the web the PDF downloads); there is no preview. Names outside Latin-1 cannot be drawn with the built-in font, so the name line is left blank for them; other scripts' glyphs are strokes, not text, so they would print. Cards traced as several glyphs (numbers 10–20, words) are not offered. The layout can be redrawn on a Canvas for a preview later. Nothing has been printed from a device yet.

## ADR-052 — Letter to picture's lowercase level (2026-12-11)

- **Context:** FR-DRG-02 lists letter to picture's levels as "2 → 3 → 4 choices → lowercase" (GAMES.md), and STATUS still said the lowercase level was not built. ADR-044 already lets a small-letter card show itself, but a child playing from a capital never meets the small letter in the game, so b is never linked to B's pictures there. A separate upper-to-lower drag game was considered; the spec names the level on letter to picture, so that is what was built.
- **Decision:** `letter_picture.json` gets a fourth level, `{"choices": 4, "lowercase": true}`. `GameData.maxLevel` is the number of levels, so the difficulty policy reaches it after three right rounds in a row at level 3 and drops back on two misses, with no code change. At that level `WordPictureGame` shows the capital's small card, found by reading the `alias` map backwards (`latin_B` → `latin_lower_b`); the pictures, the answer and the wrong pictures are the capital's, exactly as at level 3. A card with no small card (no alias entry), or a game file without `alias`, keeps the capital, so the level only changes anything where lowercase content exists. Played from a small-letter card, the level shows that card, as every level does. `tool/gen_pictures.dart` writes the level; the validator allows a fourth level only when it is the last and lowercase, and needs an `alias` map whose capitals are all different.
- **Consequences:** Letter to picture is the only game with four levels; the saved level (`game_levels`) and backups need no change. The prompt says the small card's name, which is the letter name, so the spoken word does not change between levels 3 and 4; letter sounds would need recorded audio. The other letter games stay at three levels.

## ADR-053 — Per-child settings wired: volumes, left-handed, reduce motion, trace ink (2026-12-11)

- **Context:** FR-PAR-03 asks for settings that apply without a restart. `ProfileSettings` already held music and sfx volume, left-handed, trace ink (`traceBrush`), daily limit and reduce motion. Volume was only an on/off switch; daily limit was already the FR-PAR-04 screen-time limit; reduce motion already set `disableAnimations` app-wide (ADR-021) but had no control; left-handed did nothing.
- **Decision:** The per-child screen gets a slider for music and for sound effects (off to full in fifths; a save only when the step changes, so a drag writes a few rows), switches for left-handed and reduce motion, and five trace-ink chips (the same `traceBrush` the child's ink picker writes, FR-TRC-09). Every change saves at once and refreshes the active child, which the screens watch. Left-handed mirrors the tool rails, never Home (always top-left): the coloring side tool column moves from the left edge to the right, the drawing pad's tool rows start from the right edge (same order), and on the trace screen the bottom corner buttons swap (memory hint right, Next left). The trace ink button stays top-right because Home owns top-left. Reduce motion additionally makes the coloring fill spread and magic-reveal fade, and the daily gift opening, jump to their end. "Brush" in the model is the trace ink, not a drawing-pad default, so the drawing pad keeps its own brush choice. The daily limit stays one setting (the FR-PAR-04 control), not a second one.
- **Consequences:** No schema change. Old switch values (0, 0.6, 1) sit on slider steps. The wrong-colour wiggle in colour by number still plays with reduce motion, because it is feedback, not decoration. Nobody has tried left-handed layouts with a left-handed child yet.

## ADR-054 — Audio unlock and preload on the play tap (2026-12-11)

- **Context:** FR-ONB-01: the splash play tap opens profile select and, on the web, unlocks audio. Browsers block sound (media elements and speech synthesis) until a user gesture, and Safari wants each element started from one. Music (ADR-045) and effects (ADR-049) loaded each asset on first play, so the first tune and the first pop came late. Test fakes in several files implement `AudioService`, `MusicPlayer` and `SfxPlayer`.
- **Decision:** Outputs opt in through a one-method interface, `AudioPrimer.prime()`, instead of a new method on those three interfaces, so existing fakes and silent players need no change. `JustAudioSfxPlayer` primes by loading all six effects (one player each, as before); `MusicDirector` primes by asking its player, if it is a `MusicPreloader`, to load the home tune (`/home` is where the splash leads; nothing when music is off); `JustAudioMusicPlayer` keeps the loaded asset and skips `setAsset` when that tune is played, and `play` waits up to 2 s for a preload still running. On the web each just_audio player is started at volume 0 in the same call stack as the tap and paused once loaded; `TtsAudioService` speaks a single space (flutter_tts drops an empty string), and `VoiceGate` primes even when the voice is off, since priming is silent. `AudioUnlock` (keep-alive provider, built from the voice, the music director and the sfx player) starts every primer synchronously, swallows errors, caps the wait at 3 s and runs once; later calls return the first future. The splash fires it unawaited before `startPlay`, so navigation is not held up.
- **Consequences:** Mobile gets the preload but no silent play; desktop hosts and tests have silent players, so nothing happens there. If a browser fires no end event for the blank utterance, flutter_tts on the web could think it is still speaking; it has not been seen but nobody has tried it in Safari or Chrome yet. Only the home tune is preloaded; a child who goes to profile select first still gets it, other world tunes load on first visit.

## ADR-055 — Buddy wardrobe bought with stars (2026-12-11)

- **Context:** FR-RWD-03 (Should): a buddy wardrobe paid for with stars; buying deducts stars. Schema v1 already had `rewards.spendable_stars` (added to on every star, never taken from), `rewards.equipped_json` (unused) and `owned_items` with a `kind` column (only stickers). Stars were shown to children as the total ever earned. Doodle is painted in code (`Mascot`), and the home map's bottom bar (sticker book, gallery, Doodle, grown-ups) has no room for a fifth 72 dp button on a 360 dp phone.
- **Decision:** Eight items are content in `assets/wardrobe/wardrobe.json` (id, slot, style, colour, price 1–6, spoken name), checked by `validate_content.dart`; each `style` is painted procedurally by `paintWearable` in Doodle's own body coordinates, so the same code dresses the mascot and draws the tiles. Slots are head, eyes and neck, one item each; a head item replaces the antenna. Owned items are `owned_items` rows with kind `wardrobe`; the outfit is `equipped_json` (`{"head": "wardrobe_crown"}`). `WardrobeService` (over `ProgressDao`) is the only writer: `buy` checks ownership and `spendable_stars`, spends, grants and puts the item on in one transaction (`bought`, `alreadyOwned` or `notEnoughStars`, the last two changing nothing); `toggle` puts an owned item on or off for free. No schema version bump: every column already existed, which also keeps backups from this version readable by the previous one; backups already carry both tables. The child-facing star counters (home, sticker book, wardrobe) switch to spendable stars, so buying visibly lowers the count; `total_stars` stays as the lifetime figure in the parent report. The way in is a new candy tile after the drawing pad (coat hanger over three stars), not a bottom-bar button. On the wardrobe screen prices are star pips, not numerals; an unaffordable item is grey with a padlock and still answers a tap with a soft boing and a spoken "needs more stars" hint. Doodle on the home map wears the outfit (`wornItemsProvider`).
- **Consequences:** Stars a child spends are gone from their count, which some children may find upsetting; the parent report still shows everything earned. Prices are capped at 6 so pips stay countable. A new look of an existing style is a data change, a new style needs painter code. Doodle is dressed only on the home map and the wardrobe screen, not on reward or rest screens. Not tried on a device.
