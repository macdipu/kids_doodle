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
    progress/ rewards/ backup/ parent_gate/ screen_time/ print/
    widgets/                # shared kid widgets
  features/
    splash/ profile_select/ home_map/ world/ item_picker/ item_hub/
    meet/ watch/ trace/ coloring/ drawing_pad/ game_host/ games/
    reward/ sticker_book/ gallery/ wardrobe/ parent_gate/ parent_zone/ time_up/
tool/                       # validate_content.dart, svg_to_page.dart, stroke_editor/,
                            # build_web.dart + drift_worker.dart (web build, ADR-065)
web/                        # index.html, flutter_bootstrap.js, sqlite3.wasm, drift_worker.js
test/  integration_test/
```

## Packages

| Need | Package |
| --- | --- |
| State | flutter_riverpod, riverpod_annotation, riverpod_generator |
| Navigation | go_router |
| Models | freezed, json_serializable |
| Database | drift, drift_flutter (sqlite3 WASM on web; `web/sqlite3.wasm` + `web/drift_worker.js`, ADR-065) |
| SVG / paths | flutter_svg, path_drawing |
| Games | flame |
| Animation | rive, lottie |
| Audio | just_audio, audio_session, flutter_tts |
| Files | path_provider, archive, file_picker, share_plus, gal |
| PDF | pdf (tracing sheets, ADR-051; not `printing`, which depends on `http`) |
| Device | wakelock_plus |

## Services

| Service | Key methods |
| --- | --- |
| ContentRepository | **Built:** `load(PackAssets, locale:)`, card, cardsFor, strokes, page, nameAudio, pictureWords (corrupt files are skipped and listed). **Built (ADR-057):** `strings(locale)` merged from every pack's `strings/*.json`, `voicePacks`, `voicePack(locale)`, `scriptPacks`. **Planned:** gameData |
| Phrasebook / Voice | **Built (ADR-057):** `Phrasebook` (pure Dart) resolves lines, card names and English words in the child's `voiceLocale` (locale, then `en`, then silence or the card display) with the TTS language to use; `voiceProvider` wraps `AudioService` and reads the active child at each call, so a language change applies at once. Screens and controllers speak only through it |
| AlphabetFilter | **Built (ADR-057):** pure Dart; hides cards whose script is not in the child's `alphabetPacks` (words follow their letters; scriptless cards always show; nothing installed picked = no filter). Applied by `showsCardProvider` (home worlds, hub, picker, next activity) and the activity journey |
| PackManager | **Built:** available(), installed(), ensureBundledInstalled(). **Planned:** install/remove/verify for v1.x language packs |
| AudioService | **Built:** `speak(text, {language})` (switches the flutter_tts language when it changes, ADR-057), `stop()` over on-device TTS; never throws. **Built (ADR-045):** background music through `MusicDirector` (route to track, 20% duck while speaking, per-child level) and `MusicPlayer` (just_audio). **Built (ADR-054):** `AudioUnlock` primes the voice, music and effects on the splash tap (web unlock, preload of the home tune and effects). **Planned:** playVoice/playSfx, voice queue, clip playback with TTS fallback |
| ProgressService | **Built:** `recordResult` (progress, log, stars and sticker in one transaction), `stepStars`, `starsByCard`, `stickers`, `totalStars`, static `stickerFor`. **Planned:** nextSuggestion, masterySummary |
| RewardService | Not a separate class yet: star and sticker grants live in `ProgressService`/`ProgressDao`. **Planned:** buyItem, openDailyGift |
| UnlockPolicy | **Built:** `isUnlocked(step, completedSteps, unlockAll:)` |
| ScreenTimeService | tick, remainingToday, limitReached stream |
| ParentGateService | **Built:** newChallenge, verify, isLockedOut, lockoutRemaining, isFresh, revoke (in-memory state, ADR-014) |
| BackupService | export, import, lastBackupAt |
| Tracing sheets (`core/print/`) | **Built:** `tracingSheetGlyphs(content, set)`, `layoutTracingSheets(request)` (pure marks in points), `buildTracingSheetPdf(request)` (PDF bytes); handed out through `BackupFiles.save` (ADR-051) |
| ArtworkRepository | save, list, load, delete, exportToGallery |
| SettingsService | profileSettings, update |

### Activity completion sequence

(Implemented in `features/reward/save_completion.dart`; Meet and Watch record through `features/item_hub/step_recorder.dart` without a reward screen.)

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
| `/world/:worldId/items` | ItemPicker (no separate World screen yet) | profile |
| `/card/:cardId` | ItemHub | profile |
| `/card/:cardId/meet` | Meet | profile |
| `/card/:cardId/watch` | Watch | profile |
| `/card/:cardId/trace?mode=` | Trace | profile + unlocked |
| `/coloring/:pageId?card=` | Coloring (tap fill; `mode` not yet used) | profile |
| `/draw`, `/draw/:artworkId` | DrawingPad | profile |
| `/game/:gameId?card=` | GameHost | profile |
| `/reward` | Reward | profile |
| `/stickers` | StickerBook | profile |
| `/gallery` | Gallery | profile |
| `/wardrobe` | BuddyWardrobe | profile |
| `/gate?next=` | ParentGate (only `/parent` targets are accepted) | — |
| `/parent` (tabs under `/parent/*` later) | ParentZone | gate within 5 min; no child needed |
| `/parent/print` | PrintSheets (FR-PAR-06) | same as `/parent` |
| `/timeup` | TimeUp | redirect at limit |

**Redirect order:** no profile → `/profiles`; `/parent/*` without fresh gate → `/gate`; limit reached → `/timeup`; locked step → item hub. Android back: activity → item hub; home map → no exit without gate.
