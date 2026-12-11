# Screens

20 screens in four levels: entry → home map → worlds → activities. Landscape-first; phone portrait supported for trace and coloring.

```
Tap to play → Pick your child → HOME MAP → Parent gate → Parent Zone
                                   │
     ┌──────────┬──────────┬───────┴──────┬────────────┐
 ABC Forest  123 Beach  Shape Mountain  Color Lake  Art Studio
     └──────────┴────┬─────┴──────────────┘            │
               Item picker                    Coloring / Drawing / Gallery
                     │
                 Item hub
     ┌──────┬────────┼─────────┬────────┬──────┐
    Meet  Watch  Dot trace  Free trace  Color  Play  → Reward
```

Second way in (activity first, FR-HOME-06): the child picks what to do, then what to do it on, and keeps going card after card.

```
HOME MAP → Activities island → Activity menu (6 activities)
                                   │
                    Activity picker (category row, cards with stars)
                                   │
                    activity on card A → Reward → same activity on B → …
                                       (after the last card → Activity picker)
category row: letters, animals, birds, fruits (numbers, words… as they ship); hidden when only one group has the activity
```

| # | Screen | Main widgets | Events → result |
| --- | --- | --- | --- |
| 1 | Splash | Logo loop, big Play | Tap → unlock audio, preload → profiles or home |
| 2 | Profile select | Avatars (max 4), lock icon | Tap avatar → name spoken → home |
| 3 | Home map | Islands, buddy, footprint path, sticker/gallery/wardrobe, lock | Tap island → world; buddy → suggestion |
| 4 | World | Themed scene, Learn / Games buttons | → item picker or game list |
| 5 | Item picker | CardTile grid with stars, ABC/abc toggle | Tap tile → item hub + name |
| 6 | Item hub | Big glyph + buddy animal, 6 StepButtons | Tap step → route |
| 7 | Meet | Animated glyph, picture word cards | Tap word → audio; Next → done |
| 8 | Watch | Hand animation, replay | Next → done |
| 9 | Trace | Paper + guide, brush rail, star meter, watch again | Done → reward |
| 10 | Coloring | Canvas, palette, tools, undo, clear, done | Done → save → reward |
| 11 | Game host | Round dots, board, home | Session done → reward |
| 12 | Reward | Lottie, stars, sticker reveal, buddy cheer, Next/Home | Next → next step |
| 13 | Drawing pad | Canvas, brushes, colors, backgrounds, mirror, stamps, undo/redo, save, replay | Save → gallery |
| 14 | Guided draw (v1.x) | Ghost line per step | Done → gallery |
| 15 | Sticker book | Pages, draggable stickers | Drag → placed |
| 16 | Gallery | Fridge wall | Tap → continue editing |
| 17 | Buddy wardrobe | Buddy + item shelf | Tap → buy with stars |
| 18 | Parent gate | Challenge, digit pad | Correct → next |
| 19 | Parent Zone | Profiles, Progress, Settings, Screen time, Backup, Export, About | Saves immediately |
| 20 | Time's up | Sleeping buddy, calm music | Parent gate to extend |
| 21 | Activity menu | Six activity buttons, name spoken on tap | Tap → activity picker |
| 22 | Activity picker | Activity badge, category row, card tiles with that activity's stars, hand on next | Tap card → activity; Next/reward continues to the next card |

## Shared kid widgets

`BigIconButton`, `HomeButton`, `SpeakerButton`, `StarMeter`, `CardTile`, `StepButton`, `PaletteSwatch`, `BrushChip`, `BuddyView` (Rive: idle/cheer/think/sleep), `ConfirmPictureDialog` (green tick / red cross, spoken).

## Trace screen layout

- Top: home, item name + speaker, 3 stars
- Centre: glyph on lined paper, ~70% of screen
- Bottom: brush chooser (5), watch again, next arrow (after success)

## Coloring screen layout

- Centre: page (pinch-zoom on tablets)
- Side/bottom: 12 swatches + rainbow + glitter
- Tool rail: fill, brush (3 sizes), crayon, marker, spray, eraser, stickers, patterns
- Top: undo, clear (picture confirm), save (star)
