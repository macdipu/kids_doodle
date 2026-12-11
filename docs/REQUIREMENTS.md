# Requirements

Priority: **Must** = v1.0 blocker, **Should** = v1.0 target, **Could** = v1.x. Current implementation status of each requirement is in [STATUS.md](STATUS.md).

## Scope

**In scope (v1.0):** child profiles, home world map, 5 worlds, an activity-first way in (FR-HOME-06), picture categories (words, animals, birds, fruits; FR-CNT), tracing engine, coloring studio (6 modes), drawing pad, 8 drag games, 8 mini-games, rewards, parent gate, Parent Zone, local backup, English content.

**Out of scope (v1.0):** any backend, accounts, cloud sync, ads, analytics SDKs, multiplayer, chat. Bangla pack, guided drawing, books, "trace my name" come in v1.x.

## Constraints

| ID | Constraint |
| --- | --- |
| C-01 | No backend. All logic and data on the device. |
| C-02 | Fully playable offline after install (web: after first cached visit). |
| C-03 | One Flutter codebase for Android, iOS, Web (WASM). |
| C-04 | No personal data leaves the device except a parent-exported backup file. |
| C-05 | Meets Google Play Families policy and Apple Kids Category rules. |
| C-06 | Child can use every activity without reading. |

## Platform targets

| Platform | Target |
| --- | --- |
| Android | API 23+, phones and tablets, 2 GB RAM devices supported |
| iOS / iPadOS | iOS 13+ |
| Web | Current Chrome, Edge, Safari, Firefox; installable PWA |

## Functional requirements

### FR-ONB — Launch and profiles

| ID | Requirement | Priority | Acceptance |
| --- | --- | --- | --- |
| FR-ONB-01 | Splash with one large "Tap to play" button | Must | Tap opens profile select; on web also unlocks audio |
| FR-ONB-02 | Up to 4 child profiles (nickname, avatar, age band) via parent gate | Must | 5th profile blocked |
| FR-ONB-03 | Profile select shows avatars only | Must | Avatar says nickname aloud |
| FR-ONB-04 | First run opens parent-gated quick setup | Must | Playable within 3 parent taps |
| FR-ONB-05 | Last profile pre-selected | Should | Home map in ≤ 2 taps |

### FR-HOME — Home map and worlds

| ID | Requirement | Priority | Acceptance |
| --- | --- | --- | --- |
| FR-HOME-01 | Home map: 5 islands, buddy, sticker book, gallery, grown-ups button | Must | Targets ≥ 72 dp |
| FR-HOME-02 | Footprint path to next suggested activity | Should | First unfinished step of lowest-order card |
| FR-HOME-03 | Item picker grid with star counts | Must | 0–3 stars per card |
| FR-HOME-04 | Item hub with 6 steps and lock state | Must | Steps 1–2 open; step n after n−1 (unless unlock all) |
| FR-HOME-05 | Home button on every child screen | Must | Same corner everywhere |
| FR-HOME-06 | Activity-first journey next to the letter-first one: home → activity (Meet, Watch, Dot trace, Free trace, Color, Play) → card → activity | Must | No locks on this path; finishing a card opens the same activity on the next card that has it; after the last card the activity's picker opens. Picking a card on a world map returns to the letter-first hub again |
| FR-HOME-07 | Activity picker groups cards by category (letters, numbers, words, animals, birds, fruits…) and shows only categories that have the chosen activity | Should | No empty category; a category with one activity type only is still reachable |

### FR-CNT — Content categories

Each category is bundled JSON + art like the letters (hard rule 7). Every card has a picture, a spoken name and at least one activity.

| ID | Requirement | Priority | Acceptance |
| --- | --- | --- | --- |
| FR-CNT-01 | Words: short picture words (CAT, DOG, SUN…) | Should | Meet (picture + word spoken + letters spoken), trace the word letter by letter, color the picture |
| FR-CNT-02 | Animals | Should | Meet (picture, name, animal sound), color page, matching/sorting games |
| FR-CNT-03 | Birds | Should | As FR-CNT-02 |
| FR-CNT-04 | Fruits (later vegetables, vehicles) | Should | Meet (picture, name, colour), color page, color-sort game |
| FR-CNT-05 | At least 10 cards per category at launch | Should | Validator counts cards per category |

### FR-TRC — Tracing

| ID | Requirement | Priority | Acceptance |
| --- | --- | --- | --- |
| FR-TRC-01 | Meet step: animation, name + sound, picture words | Must | Tap word plays audio |
| FR-TRC-02 | Watch step: stroke-order hand animation | Must | Replay works |
| FR-TRC-03 | Dot trace: start dot, numbered strokes, arrows, snap | Must | Off-path drag does not draw |
| FR-TRC-04 | Arrow trace with idle hint | Should | Hint after 5 s idle |
| FR-TRC-05 | Free trace with accuracy 0–100 | Must | <50 = 1★, 50–79 = 2★, ≥80 = 3★ |
| FR-TRC-06 | Memory mode | Could | Hint flashes 1 s |
| FR-TRC-07 | Enforce stroke order and direction | Must | Wrong stroke ignored with gentle cue |
| FR-TRC-08 | Tolerance by age band and input | Must | toddler 10%, preK 8%, kinder 5% of glyph height; mouse +2% |
| FR-TRC-09 | 5 trace brushes | Should | Choice persists per profile |
| FR-TRC-10 | Completion celebration | Must | Reward within 1 s |
| FR-TRC-11 | Uppercase, lowercase, 0–20, 12 shapes | Must | 85 stroke sets validate |

### FR-COL — Coloring

| ID | Requirement | Priority | Acceptance |
| --- | --- | --- | --- |
| FR-COL-01 | Tap-to-fill with ripple | Must | < 100 ms |
| FR-COL-02 | Brush inside lines | Must | Never crosses outline |
| FR-COL-03 | Free paint under outline | Should | Outline on top |
| FR-COL-04 | Color by number | Should | Wrong color wiggles |
| FR-COL-05 | Magic reveal | Could | ≥ 90% revealed completes |
| FR-COL-06 | Pattern and sticker fills | Could | Drag, pinch, rotate |
| FR-COL-07 | 12 colors + rainbow + glitter, names spoken | Must | Audio on pick |
| FR-COL-08 | Mixing pot | Should | Primary mixes correct |
| FR-COL-09 | Undo (20), clear with confirm, save | Must | Exact restore |
| FR-COL-10 | 60+ pages at launch | Must | All pass validator |

### FR-DRW — Drawing pad

| ID | Requirement | Priority | Acceptance |
| --- | --- | --- | --- |
| FR-DRW-01 | 8 brushes | Must | ≥ 55 fps on reference device |
| FR-DRW-02 | Mirror mode | Should | Live vertical mirror |
| FR-DRW-03 | Shape stamps with names | Should | Name spoken on drop |
| FR-DRW-04 | 6 backgrounds | Must | Switching keeps strokes |
| FR-DRW-05 | Undo/redo, clear, save, replay | Must | Replay in original order |
| FR-DRW-06 | Stylus pressure | Could | Width varies |

### FR-DRG — Drag games

| ID | Requirement | Priority | Acceptance |
| --- | --- | --- | --- |
| FR-DRG-01 | Shared drag engine, snap 1.5× piece size | Must | Used by all drag games |
| FR-DRG-02 | 8 drag games | Must (4) / Should (4) | 3 rounds, 3 levels each |
| FR-DRG-03 | Wrong drop returns home, no penalty | Must | No deduction |
| FR-DRG-04 | Single pointer, ignore palm touches | Must | Second finger ignored |

### FR-GAM — Mini-games

| ID | Requirement | Priority | Acceptance |
| --- | --- | --- | --- |
| FR-GAM-01 | 8 mini-games at v1.0 | Must | Rounds 60–90 s |
| FR-GAM-02 | Adaptive difficulty | Must | Level stored per profile per game |
| FR-GAM-03 | Hint after second miss | Must | Correct answer glows |
| FR-GAM-04 | No fail state or timers below kinder | Must | Timers only for kinder |

### FR-RWD — Rewards

| ID | Requirement | Priority | Acceptance |
| --- | --- | --- | --- |
| FR-RWD-01 | 1–3 stars, min 1 on completion | Must | Best kept per card per step |
| FR-RWD-02 | Sticker per completed card | Must | Appears immediately |
| FR-RWD-03 | Buddy wardrobe with stars | Should | Deducts stars |
| FR-RWD-04 | Daily gift once per day | Should | Second open blocked |
| FR-RWD-05 | Gallery | Must | 50 thumbs < 300 ms |

### FR-PAR — Parent

| ID | Requirement | Priority | Acceptance |
| --- | --- | --- | --- |
| FR-PAR-01 | Parent gate on all grown-up areas | Must | 3 fails → 60 s lockout |
| FR-PAR-02 | Progress report per child | Must | Local data only |
| FR-PAR-03 | Settings | Must | Apply without restart |
| FR-PAR-04 | Daily screen-time limit | Should | Calm end screen |
| FR-PAR-05 | Export artwork | Should | Behind gate |
| FR-PAR-06 | Print tracing PDF | Could | Generated on device |

### FR-BAK — Backup

| ID | Requirement | Priority | Acceptance |
| --- | --- | --- | --- |
| FR-BAK-01 | Export .zip (data + artwork) | Must | Import restores all profiles |
| FR-BAK-02 | Import with version check | Must | Newer schema rejected |
| FR-BAK-03 | Web backup reminder every 14 days | Should | Parent Zone only |

### FR-AUD — Audio

| ID | Requirement | Priority | Acceptance |
| --- | --- | --- | --- |
| FR-AUD-01 | Voice clip for every instruction/name/praise | Must | TTS fallback |
| FR-AUD-02 | Music ducks under voice | Must | 20% during voice |
| FR-AUD-03 | Locale-based content packs | Must | New locale = assets only |

### FR-LOC — Localisation

| ID | Requirement | Priority |
| --- | --- | --- |
| FR-LOC-01 | Voice language and alphabet chosen separately per profile | Must (model in v1.0) |
| FR-LOC-02 | Install/update/remove language packs in Parent Zone | Should (v1.x) |
| FR-LOC-03 | Native digit cards linked to Western digits | Should (v1.x) |
| FR-LOC-04 | RTL layout for Arabic-script languages | Could (v2) |
| FR-LOC-05 | Packs work offline after download | Must |

## Non-functional requirements

| ID | Area | Requirement |
| --- | --- | --- |
| NFR-01 | Performance | ≥ 55 fps on 2 GB RAM Android; input-to-ink < 50 ms |
| NFR-02 | Performance | Cold start < 2.5 s; web first load < 6 s, repeat < 2 s |
| NFR-03 | Performance | Transitions < 300 ms |
| NFR-04 | Size | Android < 80 MB; web initial < 15 MB |
| NFR-05 | Memory | Peak < 350 MB |
| NFR-06 | Offline | 100% features offline (web after first visit) |
| NFR-07 | Privacy | No data collection; no third-party data SDKs |
| NFR-08 | Compliance | Passes Play Families and Apple Kids review |
| NFR-09 | Safety | All links/shares/purchases behind gate |
| NFR-10 | Usability | Icon + audio only; targets ≥ 64 dp |
| NFR-11 | Usability | No dead ends; back never exits without gate |
| NFR-12 | Accessibility | Larger tolerance, left-handed, high contrast |
| NFR-13 | Accessibility | No flashing > 3 Hz; reduce motion |
| NFR-14 | Reliability | Transactional writes; autosave every 10 s |
| NFR-15 | Reliability | ≥ 99.5% crash-free (store vitals) |
| NFR-16 | Maintainability | Content added without code |
| NFR-17 | Maintainability | ≥ 80% coverage on engines/services |
| NFR-18 | Localisation | Correct shaping for Indic scripts; RTL-ready |
| NFR-19 | Battery | Loops pause in background |
