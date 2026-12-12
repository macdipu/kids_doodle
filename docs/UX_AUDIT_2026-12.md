# Kid UX audit, December 2026

Date: 2026-12-11/12. Branch `fix/kid-ux-audit`, from `master` 4f17aec.

Method: the app was walked on an Android emulator (Pixel 10 Pro XL image, 1344×2992 px, 480 dpi, debug build). The walker played as a 3-year-old who cannot read. For each screen, the code was also read to see what is spoken. Each screen was judged against `UX_GUIDELINES.md` and the hard rules in `CLAUDE.md`:

- Does the screen say what to do on entry?
- Is there an idle re-prompt or a pointing hand?
- Are any buttons dead or unclear?
- Are targets at least 64 dp, and 72 dp for primary buttons?
- Must the child read any text?
- Is right/wrong feedback clear?
- Can the child get stuck, or leave by accident?
- Are there too many choices?
- Are the icons consistent?

Screenshots are in `build/ux/` and are not committed. Shots 01–49 were taken before the fixes and 50–57 after.

Text-to-speech output could not be heard (the emulator ran with `-no-audio`). Spoken prompts were checked by reading the code and by widget tests that record what is spoken.

## Summary (ranked)

| # | Severity | Journey / screen | Finding | State |
| --- | --- | --- | --- | --- |
| 1 | Blocker | Parent gate (child side) | No way back. Android back closed the whole app. | **Fixed** (0f61b29) |
| 2 | Major | Every game | No spoken instruction. Drag and memory games were silent, and letter games said only "A". | **Fixed** (b15307e) |
| 3 | Major | Trace | Silent on entry. The idle hint is a silent orange ball. Start marker "2" was drawn over "1" at A's apex. | **Fixed** (1b62c6a) |
| 4 | Major | Coloring | Silent on entry. The magic wand shows a purple cover with no hint to rub it. Stickers and 123 have no instruction. | **Fixed** (b72febc) |
| 5 | Major | Hub | A locked step is dead on tap. With every step done the hub is a dead end. | **Fixed** (3242f3a) |
| 6 | Major | Drawing pad | Silent on entry. | **Fixed** (b72febc) |
| 7 | Major | Drawing pad | Tool rows scroll sideways and are cut off in portrait. In landscape the colours sit below the brushes in a half-visible scrolling panel. | **Fixed** (ADR-071) |
| 8 | Major | Content: letter coloring pages | The A page has no crossbar (it reads as "Λ"). Every letter page has an empty "ground" rectangle. | Recommendation |
| 9 | Major | Games (drag) | No hand demonstrates the drag, and games have no idle re-prompt. | **Fixed** (ADR-070) |
| 10 | Minor | Coloring | 22 choices on one screen (6 tools, 12 colours, 4 specials) is a lot for a 2–3 year old. | **Fixed** (2be8746) |
| 11 | Minor | Activity picker | No entry prompt. 10 group buttons plus up to 26 cards. Colours and fruits both use an apple. The selected group is shown only by size. | **Fixed** in part (ae0bdef) |
| 12 | Minor | Meet / Watch rewards | Meet and Watch give 1 star, which looks like a poor result. | **Fixed** (1aa4887, ADR-072) |
| 13 | Minor | Reward | Always says "Great job!". | **Fixed** (ec0b24a) |
| 14 | Minor | Shapes cards | A green "ground" bar sits under every shape. | **Fixed** (f921b48) |
| 15 | Minor | Coloring | The done tick sits beside the trash can (top right). The A page finishes after one fill. | **Fixed** in part (2be8746) |
| 16 | Minor | Icons | The padlock is both "grown-ups" and "locked step". | **Fixed** (c262b1c) |
| 17 | Minor | Home | In the debug build the map shows nothing for about 10 s on first load. | Check in release |
| 18 | Minor | Meet | Says only "A". The picture tiles do not look tappable. | **Fixed** (bd84f0e) |

## Findings by journey

### Splash, home map, worlds: OK

- **Splash** (01, 50): one big play button (72 dp+). Fine.
- **Home** (04, 51): candy tiles, a paw go-button with a trail of footprints, and Doodle greets the child. Clear.
- Minor 17: on the first launch of the debug build, the tiles appeared about 10 s after the bottom bar (03). This is probably debug-mode content loading. Measure it in a release build; if it persists, show the tiles' placeholders at once.
- **ABC road** (05, 55): round stops, stars, and a hand on the next letter. Clear.

### Parent gate from the child side: Blocker, fixed

- Screenshots: 45, 46 (before); 52, 53 (after).
- Evidence: the lock on the home map opens `/gate` with `context.go`, so the gate was the only page on the stack.
  - The gate had no Home button.
  - Android back left the app entirely (46 shows the Android launcher).
  - A child who tapped the lock was stuck.
- Fix: an 88×80 dp Home button on the gate's bar (72 dp target). Android back on the gate now goes to `/home` (`PopScope`).
  - Test: `test/features/parent_gate/parent_gate_exit_test.dart`.
  - After the fix (53), back returns to the home map.
- Landscape: the system rotation setting did not turn the gate (54 stayed portrait). The landscape fit added on master is covered by `parent_gate_layout_test.dart` at 915×412, which passes.
- The gate shows text ("Type ninety-eight"). That is intended: it is for grown-ups.

### Hub (letter-first path): Major, fixed

- Screenshots: 06, 08, 19, 25 (before); 56 (after).
- Good: the next step bounces, with a hand on it.
- Evidence 1: a locked step was grey with a padlock and `onPressed: null`, so a tap did nothing (06). Children tap what they see; a silent button reads as broken.
- Evidence 2: once all steps were done (25), no hand and no way on remained except Home.
- Fixes:
  - A locked step plays a soft boing and says "Not yet! Tap the one with the hand first."
  - With every step done, a bobbing green Next arrow with the hand goes to the next card of the same group on the map (A to B) (56).
  - `GameButton` no longer takes part in the gesture arena when disabled, so its parent can answer the tap. Before, a non-null `onTapCancel` made the disabled button win.
  - Test: `test/features/item_hub/item_hub_screen_test.dart`.

### Meet and Watch: OK, two minors

- Screenshots: 07–11.
- Meet speaks "A" and the picture word on tap. Minor 18: on entry it says only "A". The picture tiles have no hint that they can be tapped. Suggestion: "This is A! Tap the pictures."
- Watch: the hand writes the letter, with replay and Next. Fine.
- Minor 12: Meet and Watch save 1 star (16), so the hub shows 1 of 3 stars after a step that cannot be done better. Either show a tick for steps that have no score, or give them 3 stars.

### Trace (dot, free, memory): Major, fixed

- Screenshots: 12–14 (before); 57 (after).
- Evidence:
  - Nothing was said on entry; the controller spoke only the ink name when one was picked.
  - The idle hint after 5 s is an orange ball walking the stroke, with no voice.
  - On A, strokes 1 and 2 both start at the apex. The markers were painted in stroke order, so the inactive "2" covered the active "1" (12/13): the child was told to start at 2.
- Fixes:
  - On entry, once per screen: dot trace says "Trace A with your finger! Start at the orange dot.", free trace says "Now write A with your finger!", memory trace says "Watch me write A. Then you write it!". Word cards say the whole word.
  - When the idle hand first appears it also says "Watch, then follow me!".
  - The active stroke's marker is painted last, so "1" is now on top (57).
  - Test: `test/features/trace/trace_prompt_test.dart`.
- Fine as is: wrong-stroke feedback (ring on the right start plus a soft nudge) and the off-path warm band.

### Coloring: Major, fixed

- Screenshots: 17, 18, 28–34.
- Evidence:
  - The page was silent on entry (17).
  - Each tool said only its name, if anything.
  - The magic wand covers the page in purple stars with no hint to rub (32).
  - Stickers (33) and colour by number (31) have no instruction.
- Fix: the page says "Pick a color, then tap the picture to fill it!" on entry. Each tool says how to use it when picked:
  - brush: stays inside the lines
  - free paint
  - 123: tap the spaces with the same number
  - magic wand: "Rub the picture with your finger to find what is hiding!"
  - stickers
- Strings: `prompt.color.<tool>`. Tests: in `test/features/coloring/coloring_screen_test.dart`.
- Not fixed here (Minor 10, 15; fixed later, see "Minor findings fixed"):
  - 22 choices on one screen.
  - The done tick sits next to the trash can, so a child aiming for "finished" can hit clear (clear does ask for a confirm, so nothing is lost).
  - The tick does not pulse when the page could be finished.
  - Suggestions: hide the specials (rainbow, glitter, patterns, pot) for 2–3 year olds, move the tick to the bottom right, and pulse it.
- Content (Major 8, fixed, ADR-073):
  - The A page outline (`page_latin_A.json`) has no crossbar, so the coloured letter looks like "Λ" (17, 44).
  - Every letter page carries an empty "ground" rectangle (r2) that a child must fill to finish.
  - Fixed: the A page is redrawn with a crossbar and a triangular hole (it also gets an apple, a leaf and a star like the other capitals); the ground bar is removed from all capital, small-letter and digit pages (the 10 colour pages keep theirs, it is part of their scene). Strokes of A refitted; the other 25 stroke sets did not move.

### Play / games: Major, fixed

- Screenshots: 20–24, 36, 37, 48, 49.
- Evidence:
  - Letter to picture said only "A" (20); a non-reader does not know they are to find a picture.
  - Shape sorter (36), picture sort (48) and the other drag games were silent; their buckets and holes give no hint that things are dragged.
  - Memory games were silent.
  - Count and drop said "3", balloon pop and feed the monster said only the target, and missing letter said only the run.
- Fix: each round opens with the game's instruction from the voice pack (`prompt.game.<id>`, ADR-069). The round's own words go into it or after it in one utterance, because TTS stops the last utterance when a new one starts. Examples:
  - "Which picture starts with A?"
  - "Drag each shape into its hole!"
  - "The monster wants B! Drag the B cookies to its mouth."
  - "Tap two cards. Find the ones that match!"
- Games that already asked are unchanged: sound safari, dot to dot, odd one out and bubble count.
- Tests: `test/features/game_host/game_host_test.dart` and `test/features/activity_picker/picture_categories_test.dart`.
- Good: right/wrong feedback. A wrong picture fades and is named (21), a wrong drop slides back, and the second miss glows the answer.
- Fixed later (Major 9, ADR-070): a shared demo hand and idle re-prompt in the game host.
  - The first round of every game opens with the hub's hand showing the gesture once: in a drag game it picks up a piece and carries it most of the way to its place, then lets go; in a tap game it presses once. Where pressing the right one would answer the question (letter to picture, odd one out, sound safari, missing letter, feed the monster), the hand taps between the pictures or lifts a piece toward the middle instead.
  - 2–3 year olds see the hand every round.
  - With no touch, the instruction is said again and the hand shows again after 5 s (as trace does), then 8 s, then 15 s, then not until the next touch. Any touch stops the hand at once. Paused in the background and under a dialog.
  - Tests: `test/features/game_host/game_demo_hand_test.dart`, `test/core/games/idle_prompter_test.dart`, `test/core/games/game_demo_test.dart`.

### Activity-first path: OK, one minor

- Screenshots: 26–30.
- The journey works: Color B finishes and goes on to C (30).
- Minor 11:
  - No spoken prompt on the activity menu or the picker.
  - The picker shows 10 group buttons and up to 26 cards, which is a lot for 2–3 year olds.
  - Colours and fruits both show an apple (27).
  - The selected group is shown only by size.
- Suggestions:
  - a short "Pick one!" on entry;
  - a ring or glow on the selected group;
  - a different face for the colours group (for example a paint drop).

### Drawing pad: Major, fixed

- Screenshots: 39–41.
- Fixed: a new pad says "Draw anything you like with your finger!".
- Fixed later (Major 7, ADR-071): the tools are a dock of four buttons (current colour, brush, size, paper) that open trays of choices closing on a pick, so nothing scrolls on a 360×640 phone or larger in either orientation; 2–3 year olds get 4 brushes and 6 colours; every pick is spoken. The canvas grew on every tested size. As found before the fix:
  - Portrait (39): the tool, colour and size rows scroll sideways and are cut off at the right edge. A child cannot see that more is there, and a sideways swipe is a hidden gesture (hard rule 4).
  - Landscape (41): the colours are below the brush grid in a scrolling side panel and are only half visible.
  - Suggestions:
    - in portrait, show fewer brushes (4) and the 8 kid colours on a row that fits without scrolling, with more behind a "more" button;
    - in landscape, put colours first.
- The pad's Home button sits slightly lower than on other screens (minor).

### Gallery, sticker book, wardrobe: OK

- Gallery (44) and sticker book (43) are clear, with big tiles.
- Wardrobe (47) speaks its prompt.

### Reward: OK, one minor

- Stars fill one by one, with a sticker and a cheer (15, 24).
- Minor 13: always "Great job!". Suggestion: rotate 4–5 praise lines (`praise.*`).

### Minor findings fixed (2026-12-12)

Branch `fix/ux-minor-and-transitions`. Checked by widget tests, not on a device.

- Minor 10 (coloring, 22 choices): 2–3 year olds get fill, free paint, magic reveal and stickers, 8 colours, and no rainbow, glitter, pattern or pot: 12 choices (`AgeRules.simpleColoring`, ADR-029). 3–4 and 4–6 keep everything; their tools are not regrouped, because a separate tool row would take a palette row from the picture on a phone.
- Minor 15 (coloring, done tick): the tick moved to the top centre, away from undo and the red trash can, and breathes while the page can be finished. The A page no longer finishes after one fill: it has four regions (Major 8, ADR-073). Small letters and digits are one region each (the digit pages with two digits, two), so one fill finishes them.
- Minor 11 (activity picker): the menu says "What shall we do? Pick one!" and the picker "Which one? Tap it to start!" on entry (`prompt.activities`, `prompt.pick_item`). The colours group shows a rainbow palette, not the red card's apple. Not changed: the number of group buttons and cards, and the selected group's look (bigger, with a gold ring).
- Minor 18 (Meet): on entry a card with picture words says "A! A is for Apple. Tap the pictures!" (`prompt.meet`, the first picture word from the card's data). Other cards say their name as before.
- Minor 12 (Meet and Watch stars): the hub and the activity picker show a green tick for these steps, not a star meter. They still save 1 star (ADR-072).
- Minor 13 (praise): five `praise.*` lines; the reward and a tap on Doodle say one other than the last.
- Minor 14 (shape ground bar): removed from the 12 shape pages (`tool/gen_shapes.dart`). The letter and number pages lost theirs in Major 8 (ADR-073).
- Minor 16 (padlock): grown-ups buttons (home map, profile select, time's up) show a gear; the padlock means only "locked".
- Not done: Minor 17 needs a release-build check, not a code change.

### Not walked on the device

The following were judged from code only:

- the time's-up screen;
- profile select (only one child existed);
- free and memory trace;
- word cards beyond the tests;
- balloon pop, feed the monster, bubble count, dot to dot, sound safari, odd one out.

All of these have spoken prompts in code; the time's-up screen says its `prompt.time_to_rest` line on entry. None showed a blocker in code.

## What cannot be judged without children

Whether a 2–3 year old:

- understands "drag";
- finds the hand before the 5 s idle hint;
- copes with the coloring choices (12 at 2–3 since the minor fixes, 22 from 3);
- reads the padlock as "not yet";
- notices the Next arrow.

These are questions for the playtest in `ROADMAP.md` (2027-01-31, 3–5 children). Record there:

- time to first correct action on each screen;
- taps on locked or disabled things;
- accidental exits (Home, gate);
- whether the spoken instructions are heard to the end before the child taps. TTS speed and voice also matter, and no device has been tried.

Run the playtest on the release build on a real phone, with sound on.
