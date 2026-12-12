# Data model

Content models are read-only (from assets). Progress models are persisted in drift.

## Enums

```dart
enum CardType { letterUpper, letterLower, number, shape, color }
enum ScriptId { latin, bengali, devanagari, arabic, tamil, sinhala, thai, hangul, kana, han }
enum WorldId { abcForest, beach123, shapeMountain, colorLake, artStudio }
enum AgeBand { toddler, preK, kinder }
enum StepType { meet, watch, dotTrace, freeTrace, color, play }
// The dotTrace step uses dotGuide (arrowGuide later); the freeTrace step uses free (memory later).
enum TraceMode { dotGuide, arrowGuide, free, memory }
enum ColoringMode { tapFill, brushInside, freePaint, byNumber, magicReveal, patternSticker }
// The drawing pad uses the first eight (FR-DRW-01); `sticker` is the coloring sticker layer.
enum BrushType { crayon, marker, paint, chalk, rainbow, glitter, neon, stamp, sticker }
enum ActivityType { trace, coloring, drawing, dragGame, miniGame, meet, watch }
```

## Content models

```dart
@freezed
class ContentCard with _$ContentCard {
  const factory ContentCard({
    required String id,              // "latin_A"
    required CardType type,
    required ScriptId script,
    required WorldId world,
    required int order,
    required String display,         // "A"
    int? numericValue,               // links 3, ৩, ३
    String? glyphGroup,              // vowel | consonant | sign
    required Map<String, String> names,              // locale -> audio
    Map<String, String>? sounds,                     // locale -> phonic audio
    required Map<String, List<PictureWord>> pictureWordsByLocale,
    String? strokeSetId,
    String? coloringPageId,
    @Default([]) List<String> gameIds,
    String? buddyAnimal,
  }) = _ContentCard;
}

@freezed
class PictureWord with _$PictureWord {
  const factory PictureWord({required String word, required String image, required String audio}) = _PictureWord;
}

@freezed
class StrokeSet with _$StrokeSet {
  const factory StrokeSet({
    required String id, required double width, required double height,
    required List<Stroke> strokes,
  }) = _StrokeSet;
}

@freezed
class Stroke with _$Stroke {
  const factory Stroke({
    required int order,
    required List<Offset> points,    // normalised 0..1, drawing direction
    @Default(false) bool isDot,
  }) = _Stroke;
}

@freezed
class ColoringPage with _$ColoringPage {
  const factory ColoringPage({
    required String id, required String theme,
    required double width, required double height,
    required String outlinePath,
    required List<Region> regions,
    required List<String> palette,
    String? revealImage,
  }) = _ColoringPage;
}

@freezed
class Region with _$Region {
  const factory Region({required String id, required String path, int? targetColor, String? label}) = _Region;
}
```

## User and progress models

```dart
@freezed
class ChildProfile with _$ChildProfile {
  const factory ChildProfile({
    required String id, required String nickname, required String avatar,
    required AgeBand ageBand, required DateTime createdAt,
    required ProfileSettings settings,
  }) = _ChildProfile;
}

@freezed
class ProfileSettings with _$ProfileSettings {
  const factory ProfileSettings({
    @Default('en') String voiceLocale,
    @Default([ScriptId.latin]) List<ScriptId> alphabetPacks,
    @Default(false) bool nativeDigits,
    @Default(true) bool voiceOn,
    @Default(0.6) double musicVolume,
    @Default(1.0) double sfxVolume,
    @Default(false) bool leftHanded,
    @Default(true) bool upperFirst,
    @Default(false) bool unlockAll,
    AgeBand? difficultyOverride,
    @Default(0) int dailyLimitMin,
    @Default(BrushType.crayon) BrushType traceBrush,
    @Default(false) bool reduceMotion,
  }) = _ProfileSettings;
}

@freezed
class ActivityResult with _$ActivityResult {
  const factory ActivityResult({
    required String id, required String profileId, String? cardId,
    StepType? step, required ActivityType activity, String? gameId,
    required int stars, double? accuracy, required int durationSec,
    required DateTime playedAt,
  }) = _ActivityResult;
}

@freezed
class Artwork with _$Artwork {
  const factory Artwork({
    required String id, required String profileId, String? pageId,
    required String imagePath, required String thumbPath, required String dataPath,
    required DateTime createdAt, required DateTime updatedAt,
  }) = _Artwork;
}

@freezed
class RewardState with _$RewardState {
  const factory RewardState({
    required String profileId, required int totalStars, required int spendableStars,
    required Set<String> stickers, required Set<String> wardrobe,
    String? equippedHat, DateTime? lastDailyGift,
  }) = _RewardState;
}
```

## Database (drift, schema v1)

| Table | Columns | Keys |
| --- | --- | --- |
| profiles | id, nickname, avatar, age_band, settings_json, created_at, last_used_at, sort_order | PK id |
| card_progress | profile_id, card_id, step, best_stars, best_accuracy, attempts, completed_at, updated_at | PK (profile_id, card_id, step) |
| activity_log | id, profile_id, card_id, step, activity, game_id, stars, accuracy, duration_sec, played_at | PK id; idx (profile_id, played_at) |
| game_levels | profile_id, game_id, level, streak, misses, updated_at | PK (profile_id, game_id) |
| artworks | id, profile_id, page_id, kind, image_path, thumb_path, data_path, created_at, updated_at | PK id; idx (profile_id, updated_at) |
| rewards | profile_id, total_stars, spendable_stars, equipped_json, last_daily_gift | PK profile_id |
| owned_items | profile_id, item_id, kind, acquired_at | PK (profile_id, item_id) |
| screen_time | profile_id, day, seconds | PK (profile_id, day) |
| installed_packs | pack_id, version, installed_at, size_bytes | PK pack_id |
| app_meta | key, value | PK key |

### Conventions

- `card_progress.step` and `activity_log.step` store `StepType.name` (`meet`, `watch`, `dotTrace`, `freeTrace`, `color`, `play`); `activity` stores `ActivityType.name`.
- Stickers are `owned_items` rows with `kind = 'sticker'` and `item_id = 'sticker_<cardId>'`.
- The last used profile is stored in `app_meta` under `last_profile_id`.
- `rewards.last_daily_gift` is the local calendar day the daily gift was last opened, as an int `yyyyMMdd` (e.g. `20261211`); null means never (FR-RWD-04, ADR-048).
- Wardrobe items (FR-RWD-03, ADR-055) are `owned_items` rows with `kind = 'wardrobe'` and `item_id` = the item id from `assets/wardrobe/wardrobe.json` (e.g. `wardrobe_crown`). What Doodle wears is `rewards.equipped_json`, a map from slot (`head`, `eyes`, `neck`) to item id, e.g. `{"head":"wardrobe_crown"}`; unreadable values or unknown slots read as nothing worn. Buying takes the price from `spendable_stars` only (`total_stars` keeps everything ever earned) and is one transaction with the owned row and the outfit (`WardrobeService.buy`). Children see `spendable_stars`; the parent report shows `total_stars`. Both travel in backups with the rewards and owned-items rows; no schema change was needed.
- `ChildProfile.settings` is the `settings_json` column; unknown or missing keys fall back to defaults.
- Meet and Watch record 1 star (what they add to the star total); they are unscored steps, so the hub and the activity picker show a tick for them, not a star meter (ADR-072). Tap-fill coloring records 3 stars on completion.
- Drawings are `artworks` rows with `kind = 'drawing'` and no `page_id`; `data_json` is a `DrawingDocument`: `{"version":2,"background":"sky","aspect":0.5625,"strokes":[{"brush","color","width","seed","p":[x,y,…],"t":[ms,…],…}]}`. `aspect` is the canvas width / height (0.5–2.0, ADR-066); points are fractions of the canvas width (x 0..1, y 0..1/aspect) and `width` is a fraction of the width. Version 1 documents have no `aspect` and read as 1 (square), the same coordinates as before. It is stored inside the JSON, so adding it needed no schema change or migration, and backups carry it as they are. `thumb_png` is always a 256 px square (a non-square drawing letterboxed).

### Rules

- FKs to `profiles.id` with `ON DELETE CASCADE`; artwork files deleted by `ArtworkRepository`.
- Times in UTC epoch ms; `screen_time.day` is local date `yyyy-MM-dd`.
- Finishing an activity is one transaction (progress + log + rewards + items).
- Step-by-step migrations with a test per schema version.
- `activity_log` trimmed to 365 days on start.

DAOs: ProfileDao, ProgressDao, ActivityLogDao, GameLevelDao, ArtworkDao, RewardDao, ScreenTimeDao, PackDao, MetaDao.
