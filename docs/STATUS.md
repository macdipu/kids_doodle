# Implementation status

As of 2026-12-11 (`master`, with the seven drag games and the coloring modes merged). Status of each requirement in `REQUIREMENTS.md`: **Done**, **Partial** (what is missing is noted), or **Not started**. Nothing has been measured on a device yet, so every performance and size target (NFR-01 to NFR-05) is unverified.

## What works end to end

Splash → (no child yet) a default child "Buddy" is made, or (one child) that child is picked, or (two or more) profile select → home map → ABC Forest → pick a letter → hub → Meet → Watch → Dot trace → Free trace → reward with stars and sticker → Color (tap fill) → reward → Play (one of seven drag games, by letter) → reward → sticker book or gallery (saved coloring and drawings, resumable). From the home map the child can also open the drawing pad.

Second way in (activity first): home map → activities island (yellow) → pick an activity → pick a group (letters, animals, birds, fruits) and a card → that activity → reward → the same activity on the next letter (A, B, C …). Every activity and letter is open on this path.

Content: 26 uppercase Latin letters (A–Z) with cards, stroke sets and coloring pages, and 30 picture cards (10 animals, 10 birds, 10 fruits; Meet, Color and Play) on a nature island. Numbers 0–20 on the beach and 12 shapes on Shape Mountain (ADR-042: Meet, Watch, trace, Color and Play; the card face is the filled shape). 10 colours on Color Lake (ADR-043: red, blue, yellow, green, orange, purple, pink, brown, black, white; Meet, Color and Play, no tracing; the card face is a thing of that colour, such as a red apple or a white snowman). Voice is on-device text-to-speech; there are no recorded clips and no picture-word images.

## Requirements

| ID | Status | Notes |
| --- | --- | --- |
| FR-ONB-01 | Partial | Single large play button (pulsing candy button on a painted sky); no audio unlock or preload yet. Opens the home map directly when there are fewer than two children (ADR-021) |
| FR-ONB-02 | Done | Up to 4 profiles, created in Parent Zone behind the gate. Optional: with none, play makes a default "Buddy" (fox, preK) that counts toward the 4 (ADR-021) |
| FR-ONB-03 | Done | Avatars only; tapping one speaks the nickname (text-to-speech) |
| FR-ONB-04 | Changed | First run no longer opens the gate: play makes a default child and goes to the map (ADR-021). Setup is still available from the lock button |
| FR-ONB-05 | Done | The child who played last has a gold ring on profile select; splash → avatar → home is 2 taps |
| FR-HOME-01 | Partial | Big candy tiles, two a row on phones (ADR-026): one per world with content, previewing what is inside (first letters, or a picture from each group), then the activity tile (step icons) and the drawing pad; sticker book, gallery, Doodle and grown-ups along the bottom, switch child (the child's avatar) and a star counter. Doodle, a painted buddy, greets the child by name once per run and repeats the hint when tapped; a pointing hand marks the island until the first star. No wardrobe |
| FR-HOME-02 | Not started | |
| FR-HOME-03 | Done | A winding road of round stops, one per card, with stars and a tick when started; the child's avatar and a pointing hand stand on the next card and the map opens scrolled to it. No ABC/abc toggle yet (only uppercase exists) |
| FR-HOME-04 | Done | Play shows locked until games exist |
| FR-HOME-05 | Done | Home button top-left on every child screen |
| FR-HOME-06 | Done | Activities island on home → `/activities` (six activity buttons, name spoken) → `/activities/:step` (every card that has the step, stars for that step, hand on the first without stars) → the activity. `activityJourneyProvider` holds the activity; `afterStepRoute` sends Next on Meet, Watch, Trace, Play and the reward screen to the next card's same step, or back to the picker after the last. Picking a card on a world map clears it. Not tried on a device |
| FR-HOME-07 | Done | A row of group buttons above the cards, each drawn as its first card (A, the cat, the chick, the apple, the carrot), name spoken on tap; buttons wrap onto a second line instead of scrolling sideways; only groups that have the activity are shown and the row is hidden when there is one group. The journey moves on within the group and comes back to it after the last card. Not tried on a device |
| FR-CNT-01 | Done | 15 word cards (CAT, DOG, PIG, HEN, OWL, BEAR, FISH, FROG, DUCK, LION, CAR, BUS, BOAT, CORN, PEAS) on the ABC map after Z and as "Words" in the activity picker. Meet shows the picture with the word under it; a tap on the word spells it ("C, A, T. Cat!"). Dot and free trace walk the letters in turn on one board, a strip above it marking the letter being traced, then save once (mean of the letters' stars). Watch writes the letters in turn on one board (0.7 s rest between them) with the same strip, saying each letter as the hand starts it (ADR-025). Color uses the picture's page. Play is word to picture (ADR-028): the word is shown and spoken, and the child taps its picture among 2, 3 or 4. Not tried on a device |
| FR-CNT-02 | Partial | 10 animals (cat, dog, pig, bear, fish, frog, rabbit, mouse, lion, panda): Meet (picture, name spoken), Color and Play (picture memory). No animal sounds. Animals have eyebrows, not eyes (ADR-027) |
| FR-CNT-03 | Partial | 10 birds (chick, owl, duck, parrot, penguin, robin, hen, swan, toucan, peacock): Meet, Color, Play. No bird calls. Birds have eyebrows, not eyes (ADR-027) |
| FR-CNT-04 | Done | 10 fruits (apple, orange, strawberry, pear, grapes, watermelon, banana, cherries, pineapple, lemon): Meet, Color, Play. 10 vegetables (carrot, tomato, corn, pumpkin, eggplant, broccoli, peas, mushroom, potato, onion) the same way. 10 vehicles (car, bus, truck, train, boat, plane, rocket, submarine, tractor, balloon) too, in the same nature world. Picture sort sorts them by colour (ADR-030), now over all ten colours (ADR-043) |
| FR-CNT-05 | Done | 10 cards per category, drawn from shapes by `tool/gen_pictures.dart` (ADR-023). Play takes turns card by card between picture memory (`picture_memory`: the faces are the cards of the child's group, 3 → 4 → 6 pairs) and picture sort (`picture_sort`: pictures into the bucket of their colour, 2 → 3 → 4 colours; ADR-030), so a picture card earns its sticker there; stickers and memory cards show the picture |
| FR-TRC-01 | Partial | Letter and words spoken; picture-word images are grey placeholders |
| FR-TRC-02 | Done | Replay works. Words are written letter by letter (`WordAnimator`) |
| FR-TRC-03 | Done | Numbered start markers, arrows, snap |
| FR-TRC-04 | Done | Arrow guide (chevrons, no snapping) is used for kinder; dot guide for younger children. After 5 s idle a hand walks the rest of the stroke and repeats until the child touches again |
| FR-TRC-05 | Done | Accuracy and 1–3 stars |
| FR-TRC-06 | Not started | Memory mode |
| FR-TRC-07 | Done | Wrong stroke ignored; a ring pulses on the right starting point with a light haptic tap. The off-path guide band turns warm while the finger is off the path. No sound yet |
| FR-TRC-08 | Done | Tolerance from the profile's age band; mouse and curved-script adjustments in `TraceConfig` |
| FR-TRC-09 | Not started | One ink style only |
| FR-TRC-10 | Done | Reward screen after the result is saved; timing not measured |
| FR-TRC-11 | Partial | 74 of 85 stroke sets: uppercase A–Z, lowercase a–z (generated by `tool/gen_lowercase.dart`, ADR-041), digits 0–9 (generated by `tool/gen_numbers.dart`, ADR-036) and 12 shapes (circle, square, triangle, star, heart, diamond, oval, rectangle, pentagon, hexagon, crescent, cross; generated by `tool/gen_shapes.dart`, ADR-042); 10–20 are traced digit by digit, like words, so they need no sets of their own |
| FR-COL-01 | Partial | Tap fill fills on pointer-down, and the new colour spreads from the finger over 250 ms, clipped to the region (also in colour by number). The < 100 ms target is not measured on a device |
| FR-COL-02 | Partial | Brush tool on every coloring page: a stroke is clipped to the region where it started, so it never crosses the outline. One brush width (4.5% of the page). A bucket fill covers that region's strokes (undo brings them back). A done button finishes a brushed page. Tested with simulated pointers only, not on a device |
| FR-COL-03 | Partial | Free paint tool: strokes go anywhere on the page, and region edges and the outline are drawn over them. Strokes layer in the order they were made. Shares the brush's width, undo and done button. Not tried on a device |
| FR-COL-04 | Partial | "123" tool: the swatches become the page's own palette, numbered from 1, and each region not yet in its colour shows its number. The right colour fills; a wrong one fills nothing, wiggles the region's number, glows the right swatch and speaks its colour. Filling every region finishes the page. Uses the shipped `targetColor` and `palette`; no content change. Not tried on a device; the numerals use the default font |
| FR-COL-05 | Partial | Magic wand tool: a starry purple cover hides the finished picture (each region in its colour-by-number colour, or a kid colour where the page gives none) and the finger rubs it away. Revealed share is counted on a 64 × 64 grid of cells inside the regions (`lib/core/coloring/reveal_mask.dart`); at 90 % the cover fades, the picture becomes the page (undoable) and the step saves like a filled page. Colours, pot, undo, clear and done are hidden or off while the cover is up. Uses no reveal image (`revealImage` stays unused). Not tried on a device |
| FR-COL-06 | Partial | Pattern fills: a pattern swatch after glitter fills a region with stripes, dots, checks or waves in the last plain colour over a pale tint of it; tapping the chosen swatch again moves to the next pattern, and its name is spoken. Patterns line up across regions. Fill only. Stickers: a sticker tool offers six shape stickers (star, heart, circle, triangle, diamond, hexagon, named aloud when picked). A tap puts one down, one finger drags it, two fingers pinch to resize and twist to turn it, and letting go off the page takes it away; each gesture is one undo step. Stickers sit on top of the outline and are saved with the page. Not tried on a device with real two-finger input |
| FR-COL-07 | Done | 12 colours plus rainbow (hard bands left to right) and glitter (gold with seeded sparkles, so a redraw and the thumbnail match), all named aloud when picked. Rainbow and glitter are fill-only swatches; a brush tool rings the last plain colour again |
| FR-COL-08 | Done | Mixing pot after the swatches: tap it, tap two colours, and the mix becomes the chosen colour (for fills and brushes) and is named aloud. Red + yellow = orange, blue + yellow = green, red + blue = purple, red + white = pink, + black = darker, + white = lighter, other pairs averaged and named after the nearest colour (`lib/core/coloring/mixing.dart`). Hidden in colour by number |
| FR-COL-09 | Done | Undo (20), clear with picture confirm, autosave (3 s after the last change, on leaving, on app pause), resume on reopen |
| FR-COL-10 | Done | 154 pages, all passing the validator: 26 uppercase and 26 lowercase letters, 21 numbers, 12 shapes, 10 colours (ADR-043) and 59 pictures. All are generated from simple shapes by the `tool/gen_*.dart` scripts; no artist pages yet |
| FR-DRW-01 | Partial | 8 brushes (crayon, marker, paint, chalk, rainbow, glitter, neon, stamp), 3 sizes, 12 colours. Finished strokes are baked into one image so a frame draws that plus the live stroke; frame rate not measured on a device |
| FR-DRW-02 | Done | Mirror toggle: the reflection is drawn live and saved with each stroke |
| FR-DRW-03 | Done | Stamp brush with 6 shapes; the shape's name is spoken as it is dropped (text-to-speech) |
| FR-DRW-04 | Done | 6 backgrounds; switching keeps every stroke |
| FR-DRW-05 | Done | Undo (50), redo, clear (picture confirm), autosave (3 s, on leaving, on pause), reopen from the gallery, replay at 2× in the original order with long pauses shortened |
| FR-DRW-06 | Partial | Stylus pressure widens or thins the line; only tested with simulated values, not a real stylus |
| FR-DRG-01 | Done | `lib/core/drag_game`: snap 1.5× piece size, lift, float home |
| FR-DRG-02 | Partial | 8 of 8 games, 3 levels each: Shape sorter, Shadow match (silhouettes; level 3 uses look-alike shapes), Color sort (buckets take several items; level 3 is shades of blue), Size order (3 → 4 → 5 sizes), Number train (1–5 → a run inside 1–10 → 2 missing cars), Count and drop (basket number spoken, counted aloud, 2 spares; 1–5 → 3–7 → level 3 mixes "add" (some already in, up to 8) and "take away" (the basket starts with 2–8, the child drags the extra 1–3 to a tray and hears what is left)), Build a picture (2 parts → 3–4 parts, slots outlined → only a grey shadow; 6 pictures). Letters take turns opening them (ADR-020). Letter to picture (ADR-031) is a tap game on the word-to-picture board: the letter is shown and spoken, the child taps the picture whose name starts with it (2 → 3 → 4 pictures; the others never start with that letter). Every letter but Q has pictures and lists it first; Play takes turns through a card's games, so the drag games still come round (ADR-032). Lowercase level not built |
| FR-DRG-03 | Done | Wrong drop floats home, shakes the hole, no penalty |
| FR-DRG-04 | Done | Single pointer; second finger ignored |
| FR-GAM-01 | Partial | 7 of 8. Feed the monster (ADR-040): the monster asks for a letter or number (spoken, and shown on its bib); cookies carry letters or numbers; drag the right ones into its mouth (eaten, "Yum!"); others bounce back as misses; fourth in every letter's Play turns and in the numbers' turns. Dot-to-dot (ADR-039): 4–18 numbered dots around a shape (12 shapes); touch them in order, each says its number and a line joins it; the last fills the shape and names it; the next dot is ringed on level 1 and after a second miss; in the numbers' Play turns. Bubble count (ADR-038): 1–10 bubbles; each pop says the count so far; then "How many?" and 2–3 numbers wake up; played from a number 1–10, that many bubbles; in the numbers' Play turns. Balloon pop (ADR-037): the called letter or number is shown and spoken; 4–8 balloons rise and come back round; a touch pops one that carries it and says its name, another wobbles and counts as a miss; third in every letter's Play turns and in the numbers' turns. Missing letter (ADR-034): a run of 3 or 4 letters in order with one gap, spoken with a pause; tap the letter that fills it among 2–4; played from a letter, that letter is the gap; second in every letter's Play turns. Odd one out (ADR-033): three or four pictures, one from another group; a spoken question and a speaker instead of a word; level 3 takes the odd one from a group easy to mix up (fruits and vegetables, animals and birds); in the Play turns of every picture card but things. Memory cards (widgets, 3 levels: 3 pairs of shapes, 4 pairs of shapes, 6 pairs of letters). Turn two cards; a match stays up and its face is spoken, a mismatch turns back after 1 s (or at the next tap) and counts as a miss; the second miss glows the first card's partner. Mini-games run in the same game host as the drag games (`GameRound`; a tap game has its own board widget) and take turns with them in the letters' Play step. Rounds are not timed against 60–90 s. Sound safari is not started (it needs recorded letter sounds) |
| FR-GAM-02 | Done | Adapts between rounds; the level reached is stored per child and game (`game_levels`) and resumed next time. The streak and miss counters in the table are unused |
| FR-GAM-03 | Done | Matching piece and hole glow after the 2nd miss in a round |
| FR-GAM-04 | Done | No fail state; no timers (kinder timers not built) |
| FR-RWD-01 | Done | Best stars kept per card and step |
| FR-RWD-02 | Done | Sticker is granted on the first finished free trace or Play, whichever comes first (ADR-013) |
| FR-RWD-03 | Not started | Wardrobe |
| FR-RWD-04 | Not started | Daily gift |
| FR-RWD-05 | Done | Gallery shows saved coloring pages and drawings (newest first); tap continues. Delete and export are parent-side (FR-PAR-05) |
| FR-PAR-01 | Done | 3 wrong answers lock for 60 s; the lockout is saved (`app_meta`) so restarting the app does not clear it (ADR-014). The 5-minute pass window is still in memory |
| FR-PAR-02 | Done | Parent Zone → child → Progress report: stars, stickers, cards tried, minutes per day (7 days), steps finished, cards needing practice (1-star trace/play), recent activity. Time comes from the activity log (the `screen_time` table is not written yet) |
| FR-PAR-03 | Partial | Per-child screen (Parent Zone → tune icon): age band (it now shapes the child screens: ADR-029), voice on/off, unlock every step; saved at once and applied to the active child. Music/sfx volume, left-handed, brush, daily limit and reduce motion are in the model but not wired, so not shown |
| FR-PAR-04 | Done | Per-child daily limit (Off/15/30/60 min) in child settings. Foreground time is counted every 5 s into `screen_time`; at the limit child screens redirect to a calm rest screen (moon, switch child, grown-ups lock). Raising the limit ends it at once. Time is only counted while a limit is set, and Parent Zone time counts while that child is still active. Not tried on a device |
| FR-PAR-05 | Done | Parent Zone → child → Pictures: save a coloring page or drawing as a 1536 px PNG (redrawn from the vector data) through the share sheet / download, or delete it |
| FR-PAR-06 | Not started | Print tracing PDF |
| FR-BAK-01 | Done | Parent Zone → Backup → Save: one .zip (profiles, progress, rewards, game levels, screen time, artwork with previews) through the share sheet / web download. Not tried on a device |
| FR-BAK-02 | Done | Restore replaces all data after a confirm; a newer schema, a foreign file or a damaged row is rejected with a parent notice and changes nothing |
| FR-BAK-03 | Done | Web build only: a reminder card on Parent Zone when never backed up or 14+ days since. "Last backup" is only recorded after the file was really handed over |
| FR-AUD-01 | Partial | Text-to-speech only, no clips |
| FR-AUD-02 | Not started | Music and ducking |
| FR-AUD-03 | Partial | Content model supports locales; only `en` exists |
| FR-LOC-01 | Partial | `voiceLocale` and `alphabetPacks` are in the model; nothing else uses them yet |
| FR-LOC-02 to 05 | Not started | |

## Next up

**Release target: v1.0 on Google Play by 2027-02-28** (Android only; submit by 2027-02-14; ADR-035). Weekly milestones are in ROADMAP.md; where the list below differs, the milestones win.

Suggested order for the next sessions. Keep this list current: remove items when done, and add the requirement IDs you touch to the commit message.

1. ~~Artwork saving and the gallery~~ — done for coloring pages and drawings (ADR-016) with parent-side export and delete.
2. ~~Play step and the first drag game~~ — done (ADR-017). Six more drag games added (ADR-020), and the first mini-game, Memory cards. Letter to picture is the letter-specific Play game for 25 letters (ADR-031), and Play takes turns through each card's games (ADR-032). Left over: 1 mini-game (FR-GAM-01: sound safari, which needs recorded letter sounds; ADR-033, ADR-034 and ADR-037 to ADR-040 cover the rest); a picture for Q (no Q word fits young children without a person; Q keeps the drag games) (each child's game level is stored).
3. **Picture categories, part 3** (FR-CNT). Done (ADR-023, ADR-024): picture cards, nature world, category row, 50 pictures (vegetables and vehicles added), 15 words, picture memory, Watch for words (ADR-025), word to picture as the words' Play step (ADR-028). Next:
   1. Meet: animal and bird sounds (recorded clips later; text-to-speech says the name now).
   2. ~~A picture game beside memory~~ — picture sort (ADR-030). Next: a picture game that uses the word or the sound (letter to picture).
4. **Refit strokes to the tracing font** (FR-TRC-11): pick and bundle the school-style font, then fix the stroke/glyph mismatch on A–F, M, O, P and R, ideally by writing `tool/stroke_editor`. Add recorded real-finger traces to the fixtures.
5. **Check on a real device and in a browser**: run on a low-end Android phone and Chrome, listen to the text-to-speech, and measure frame rate and input latency against NFR-01 and `TESTING.md`. Only the Android emulator has been used so far (home tiles, brows, a 2–3 child's screens).
6. ~~Drawing pad~~ — done (ADR-019). Left over: the rest of coloring (device check of stickers and the other modes), a real-device check of brush frame rate, and a real-stylus check.
7. **More content**: picture-word images for Meet (numbers 0–20 done, ADR-036; lowercase a–z done, ADR-041; shapes done, ADR-042; colors done, ADR-043). Left over: recorded colour names, and a colour level for the shape games.
8. ~~Screens by age band~~ — done (ADR-029). Left over: decide whether words should open at 3–4; give 2–3 simpler content once there is some (fewer letters, shapes first); check the 1.2× scale on a small phone.

Smaller loose ends: the seven drag games and memory cards had no shape, colour or number cards behind them (shape cards now take turns through shape sorter, shadow match, memory cards, size order and build a picture, ADR-042; colour cards through color sort, picture sort and colour memory, ADR-043), so they are attached to the letters' Play step as stand-ins, taking turns by letter (a letter-based game should replace them); their art and sounds are placeholders (shape, colour and number names via text-to-speech; numerals on the train use the default font); the wrong-stroke and off-path cues have no sound yet; memory mode (FR-TRC-06) and trace brushes (FR-TRC-09) are not built.

## Known gaps worth knowing before you build on this

- **Strokes vs glyphs:** the stroke sets were authored independently of the coloring-page glyphs and do not line up on A, B, C, D, E, F, M, O, P and R. They need refitting once the tracing font is chosen (see `TRACING_ENGINE.md`).
- **Coloring art:** simple geometric shapes. Q and R have a faint hidden slit joining the hole to the outside.
- **No real-device check** of any screen has been done; widget tests, a web build and the Android emulator only.
- **Audio** has never been listened to.
