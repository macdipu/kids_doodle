# Games

All games plug into one `GameHost` screen through a common contract, so rounds, hints, difficulty, rewards and audio are written once.

## Contract

```dart
abstract class GameDefinition {
  String get id;
  Set<WorldId> get worlds;
  int get roundsPerSession => 3;
  RoundSpec buildRound(GameContext ctx, int level, Random rng);
  Widget buildBoard(RoundSpec round, GameEvents events);
}

class GameContext {
  final ChildProfile profile;
  final ContentCard? focusCard;
  final ContentRepository content;
  final AudioService audio;
}

abstract class GameEvents {
  void correct(String itemId);
  void wrong(String itemId);
  void roundComplete();
}
```

- `GameRegistry`: id → definition. New game = one class + registration + JSON.
- As built (differs from the sketch above): `GameDefinition.buildRound(GameData, level, Random, Size board)` returns a `GameRound`. Drag games extend `DragGameDefinition` and return a `RoundSpec` played on the shared drag board. A tap game returns its own round type (`MemoryRound`), and `GameHostScreen` shows that game's board widget (`MemoryBoardView`) instead; `GameHostController` passes taps to the round and reports correct and wrong to `GameSession`, so rounds, hints, difficulty, stars and saving are shared. A mini-game's result is logged as `miniGame`.
- Memory cards (`memory_cards.json`): each level has `pairs` (2–6, so 12 cards stay at least 72 dp on a small phone) and `faces` (shape names, or letters and numerals of one or two characters). Cards turn on finger down; a mismatch turns back after 1 s or at the next tap.
- `GameHostController`: loads level, builds rounds, counts, hints on 2nd miss, reward after last round.
- `DifficultyPolicy`: levels 1–3; 3 correct in a row → +1; 2 misses in a round → −1.
- Stars: misses ≤ 1 → 3; ≤ 4 → 2; else 1.
- No fail state or timer below kinder age band.

## Demo hand and idle re-prompt (ADR-070)

- `GameDemoOverlay` sits over every board in `GameHostScreen` and plays the controller's `demo` once with the hub's hand (`PointingHand`). It ignores touches; any pointer down or up on the screen stops it at once (`GameHostController.touched`).
- Each game declares how the hand shows it: `"demo"` in `games/<id>.json` (`answer`, `neutral`, `none`), else `GameDefinition.demo` (`answer`). `GameSession.demoFor` asks the round (or, in a drag game, the `DragBoard`) for the move as it stands now:

| Round | `answer` | `neutral` |
| --- | --- | --- |
| Drag (`DragBoard`) | First piece at home carried 65 % toward a target it fits, then let go | First piece at home lifted toward the middle of the targets (feed the monster) |
| Memory cards | Press on the first card face down | Middle of the board |
| Word to picture board (letter to picture, word to picture, odd one out, sound safari, missing letter and number) | Press on the right picture (not used: their files say `neutral`) | Tap between the first two pictures |
| Bubble count | Press on a bubble still up | Between the first two numbers once counted |
| Dot-to-dot | Press on the next dot | Middle of the board |
| Balloon pop | (none: balloons fly) | Middle of the sky |

- When: the first round of a session; every round for 2–3 (`AgeRules.gameDemoEveryRound`).
- Idle re-prompt (`IdlePrompter`): after 5 s with no touch (as the trace hint), then 8 s, then 15 s, the round's opening words (`prompt.game.<id>`, ADR-069) are said again and the hand shows again; then nothing until the next touch, which starts the waits over. Not while a piece is held or between rounds. Paused while the app is in the background or a dialog or another screen is on top.
- A drag demo's carried piece is drawn by `DragBoardPainter` from `demoFrame`; the board's state is never changed by a demo.

## Drag engine (`lib/core/drag_game/`)

| Class | Responsibility |
| --- | --- |
| DragGameSpec | pieces, targets, `matches(piece, target)`, `completeAt` (spares allowed), `initiallyPlaced` |
| Piece / Target | id, image, home, size, payload; a target's `capacity` (default 1) — full targets are skipped on drop |
| DragBoard | Layout; single active pointer |
| DragPhysics | Lift 1.1× + shadow; piece 24 dp above finger; snap < 1.5× size; spring back 250 ms |
| DropResolver | Nearest target in radius; emits correct/wrong |
| RoundSpec.looks | How each piece and target is drawn without images (shape, colour, drawn scale, numeral; hole, silhouette or bucket) |
| RoundSpec.decorations | Board items that are not dragged or dropped on (the train engine, filled-in cars) |
| RoundSpec.prompt / sayOnCorrect | Spoken at round start; spoken after a correct drop (default: the piece's name) |

Pieces ≥ 72 dp. Wrong drop: float home, target shakes, no penalty. Right drop: snap, sound, item reacts, praise.

## Drag games

| Game | Match rule | Skill | Levels |
| --- | --- | --- | --- |
| Shape sorter | shape == hole | Shapes | 3 → 6 shapes → rotated holes → colour (3 shapes in red and blue, holes rimmed in a colour; shape and colour must match, ADR-061) |
| Shadow match | id == silhouette | Visual matching | 3 → 6 → similar → colour (3 shapes in red and blue, each shadow a dark shade of its colour, ADR-061) |
| Build a picture | shape fits slot | Composition | guided → free |
| Letter to picture | tap the picture whose name starts with the letter (a tap game on the word-to-picture board, ADR-031) | Letter sounds | 2 → 3 → 4 choices → lowercase (a fourth level: the small letter with 4 pictures, ADR-052) |
| Count and drop | count reached | Counting | 1–5 → 1–10 → add/take |
| Number train | slot == number | Order | 1–5 → 1–10 → missing |
| Color sort | color == bucket | Colors | 2 → 4 → shades |
| Picture sort | picture colour == bucket | Colors (picture cards) | 2 → 3 → 4 colours, 2 pictures each |
| Size order | rank == slot | Comparison | 3 → 5 items |

## Mini-games

| Game | Action | Learns | Tech |
| --- | --- | --- | --- |
| Balloon pop | Pop balloons with the called letter/number (built with widgets, not Flame: ADR-037) | Recognition | Widgets |
| Bubble count | Pop, then tap how many (built: ADR-038) | Counting | Widgets |
| Feed the monster | Drag food with right letter to mouth (built on the drag board; letter names until letter sounds are recorded, ADR-040) | Letter sounds | Widgets |
| Memory cards | Flip pairs | Memory | Widgets |
| Fishing | Tap fish with called shape/color | Shapes, colors | Flame |
| Missing letter | A-_-C (built: letters in order with a gap, on the word-to-picture board, ADR-034) | Sequence | Widgets |
| Dot-to-dot | Connect 1–20 (built: touch the dots in order, ADR-039) | Number order | Widgets |
| Puzzle pieces | 4–9 jigsaw | Spatial | Widgets |
| Odd one out | Tap the one that doesn't belong (built: pictures of one group and one of another, on the word-to-picture board, ADR-033) | Classification | Widgets |
| Car race | Steer through right number | Numbers | Flame |
| Sound safari | Hear phonic, tap animal (built: the letter is heard, not shown, and 2–4 animals and birds are shown on the word-to-picture board; text-to-speech says the letter name until letter sounds are recorded, ADR-059) | Phonics | Widgets |
| Rhythm clap | Tap drum n times | Counting | Widgets |

v1.0 ships 8: balloon pop, bubble count, feed the monster, memory cards, missing letter, dot-to-dot, odd one out, sound safari. All eight are built.

Flame games pause on app background.
