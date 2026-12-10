# Architecture

Five layers in one Flutter codebase. Each layer depends only on layers below it. Nothing leaves the device except a parent-exported backup file.

```
┌─────────────────────────────────────────────────────────────┐
│ Presentation   child screens · Parent Zone · kid widgets     │
├─────────────────────────────────────────────────────────────┤
│ State/nav      Riverpod controllers · go_router guards       │
├─────────────────────────────────────────────────────────────┤
│ Engines        tracing · coloring · drawing · game framework │  (pure Dart)
├─────────────────────────────────────────────────────────────┤
│ Services       content · audio · progress/rewards · backup   │
├─────────────────────────────────────────────────────────────┤
│ Data (device)  bundled assets · drift DB · artwork files     │
└─────────────────────────────────────────────────────────────┘
```

## Package structure

```
lib/
  main.dart                 # runZonedGuarded, ProviderScope
  app/                      # App widget, router.dart, theme, l10n
  core/
    domain/                 # freezed models + enums
    db/                     # AppDatabase, tables, DAOs, migrations
    content/                # ContentRepository, PackManager, parsers
    audio/                  # AudioService, TTS fallback
    tracing/ coloring/ drawing/ drag_game/ games/
    progress/ rewards/ backup/ parent_gate/ screen_time/
    widgets/                # shared kid widgets
  features/
    splash/ profile_select/ home_map/ world/ item_picker/ item_hub/
    meet/ watch/ trace/ coloring/ drawing_pad/ game_host/ games/
    reward/ sticker_book/ gallery/ wardrobe/ parent_gate/ parent_zone/ time_up/
tool/                       # validate_content.dart, svg_to_page.dart, stroke_editor/
test/  integration_test/
```

## Packages

| Need | Package |
| --- | --- |
| State | flutter_riverpod, riverpod_annotation, riverpod_generator |
| Navigation | go_router |
| Models | freezed, json_serializable |
| Database | drift, drift_flutter (sqlite3 WASM on web) |
| SVG / paths | flutter_svg, path_drawing |
| Games | flame |
| Animation | rive, lottie |
| Audio | just_audio, audio_session, flutter_tts |
| Files | path_provider, archive, file_picker, share_plus, gal |
| PDF (v1.x) | pdf, printing |
| Device | wakelock_plus |

## Services

| Service | Key methods |
| --- | --- |
| ContentRepository | load(locale), card(id), cardsFor(world), strokes(id), page(id), gameData(id) |
| PackManager | available(), installed(), install(id), remove(id), verify(id) |
| AudioService | preload(paths), playVoice, playSfx, playMusic, stopAll — voice queue, music ducking, TTS fallback |
| ProgressService | recordResult, stepState, nextSuggestion, masterySummary |
| RewardService | grantForResult, buyItem, openDailyGift, stickerFor |
| UnlockPolicy | isUnlocked(profile, card, step) |
| ScreenTimeService | tick, remainingToday, limitReached stream |
| ParentGateService | newChallenge, verify, isLockedOut |
| BackupService | export, import, lastBackupAt |
| ArtworkRepository | save, list, load, delete, exportToGallery |
| SettingsService | profileSettings, update |

### Activity completion sequence

1. Controller calls `ProgressService.recordResult(result)`.
2. One DB transaction: upsert `card_progress` (keep best), insert `activity_log`, `RewardService.grantForResult` updates `rewards` + `owned_items`.
3. Returns `CompletionOutcome` (stars, new sticker, unlocked step).
4. Navigate to `/reward` with the outcome.

## Providers

| Provider | Type | Lifetime |
| --- | --- | --- |
| appDatabaseProvider | Provider | keepAlive |
| contentRepositoryProvider | FutureProvider | keepAlive |
| activeProfileProvider | Notifier | keepAlive |
| profileSettingsProvider | StreamProvider | keepAlive |
| worldCardsProvider(world) | FutureProvider.family | autoDispose |
| itemHubProvider(cardId) | FutureProvider.family | autoDispose |
| traceControllerProvider(cardId, mode) | Notifier.family | autoDispose |
| coloringControllerProvider(pageId, mode) | Notifier.family | autoDispose |
| drawingControllerProvider(artworkId?) | Notifier.family | autoDispose |
| gameHostControllerProvider(gameId, cardId?) | Notifier.family | autoDispose |
| rewardStateProvider | StreamProvider | keepAlive |
| screenTimeProvider | Notifier | keepAlive |
| parentGateProvider | Notifier | autoDispose |

## Routes

| Path | Screen | Guard |
| --- | --- | --- |
| `/` | Splash | — |
| `/profiles` | ProfileSelect | — |
| `/home` | HomeMap | profile |
| `/world/:worldId` | World | profile |
| `/world/:worldId/items` | ItemPicker | profile |
| `/card/:cardId` | ItemHub | profile |
| `/card/:cardId/meet` | Meet | profile |
| `/card/:cardId/watch` | Watch | profile |
| `/card/:cardId/trace?mode=` | Trace | profile + unlocked |
| `/coloring/:pageId?mode=` | Coloring | profile |
| `/draw`, `/draw/:artworkId` | DrawingPad | profile |
| `/game/:gameId?card=` | GameHost | profile |
| `/reward` | Reward | profile |
| `/stickers` | StickerBook | profile |
| `/gallery` | Gallery | profile |
| `/wardrobe` | BuddyWardrobe | profile |
| `/gate?next=` | ParentGate | — |
| `/parent/*` | ParentZone tabs | gate within 5 min |
| `/timeup` | TimeUp | redirect at limit |

**Redirect order:** no profile → `/profiles`; `/parent/*` without fresh gate → `/gate`; limit reached → `/timeup`; locked step → item hub. Android back: activity → item hub; home map → no exit without gate.
