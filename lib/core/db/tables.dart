import 'package:drift/drift.dart';

// Times are UTC epoch ms (ints). screen_time.day is a local 'yyyy-MM-dd'.

class Profiles extends Table {
  TextColumn get id => text()();
  TextColumn get nickname => text()();
  TextColumn get avatar => text()();
  TextColumn get ageBand => text()();
  TextColumn get settingsJson => text().withDefault(const Constant('{}'))();
  IntColumn get createdAt => integer()();
  IntColumn get lastUsedAt => integer().nullable()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

class CardProgress extends Table {
  TextColumn get profileId =>
      text().references(Profiles, #id, onDelete: KeyAction.cascade)();
  TextColumn get cardId => text()();
  TextColumn get step => text()();
  IntColumn get bestStars => integer().withDefault(const Constant(0))();
  RealColumn get bestAccuracy => real().nullable()();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  IntColumn get completedAt => integer().nullable()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {profileId, cardId, step};
}

@TableIndex(
  name: 'activity_log_profile_played',
  columns: {#profileId, #playedAt},
)
class ActivityLog extends Table {
  TextColumn get id => text()();
  TextColumn get profileId =>
      text().references(Profiles, #id, onDelete: KeyAction.cascade)();
  TextColumn get cardId => text().nullable()();
  TextColumn get step => text().nullable()();
  TextColumn get activity => text()();
  TextColumn get gameId => text().nullable()();
  IntColumn get stars => integer()();
  RealColumn get accuracy => real().nullable()();
  IntColumn get durationSec => integer()();
  IntColumn get playedAt => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

class GameLevels extends Table {
  TextColumn get profileId =>
      text().references(Profiles, #id, onDelete: KeyAction.cascade)();
  TextColumn get gameId => text()();
  IntColumn get level => integer().withDefault(const Constant(1))();
  IntColumn get streak => integer().withDefault(const Constant(0))();
  IntColumn get misses => integer().withDefault(const Constant(0))();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {profileId, gameId};
}

@TableIndex(name: 'artworks_profile_updated', columns: {#profileId, #updatedAt})
class Artworks extends Table {
  TextColumn get id => text()();
  TextColumn get profileId =>
      text().references(Profiles, #id, onDelete: KeyAction.cascade)();
  TextColumn get pageId => text().nullable()();
  TextColumn get kind => text()();
  // Vector document (fills or strokes) and a small PNG preview. Stored in the
  // database so native and web share one implementation (ADR-016).
  TextColumn get dataJson => text()();
  BlobColumn get thumbPng => blob()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

class Rewards extends Table {
  TextColumn get profileId =>
      text().references(Profiles, #id, onDelete: KeyAction.cascade)();
  IntColumn get totalStars => integer().withDefault(const Constant(0))();
  IntColumn get spendableStars => integer().withDefault(const Constant(0))();
  TextColumn get equippedJson => text().withDefault(const Constant('{}'))();
  IntColumn get lastDailyGift => integer().nullable()();

  @override
  Set<Column> get primaryKey => {profileId};
}

class OwnedItems extends Table {
  TextColumn get profileId =>
      text().references(Profiles, #id, onDelete: KeyAction.cascade)();
  TextColumn get itemId => text()();
  TextColumn get kind => text()();
  IntColumn get acquiredAt => integer()();

  @override
  Set<Column> get primaryKey => {profileId, itemId};
}

class ScreenTime extends Table {
  TextColumn get profileId =>
      text().references(Profiles, #id, onDelete: KeyAction.cascade)();
  TextColumn get day => text()();
  IntColumn get seconds => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {profileId, day};
}

class InstalledPacks extends Table {
  TextColumn get packId => text()();
  IntColumn get version => integer()();
  IntColumn get installedAt => integer()();
  IntColumn get sizeBytes => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {packId};
}

class AppMeta extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}
