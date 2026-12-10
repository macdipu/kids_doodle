// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'progress_dao.dart';

// ignore_for_file: type=lint
mixin _$ProgressDaoMixin on DatabaseAccessor<AppDatabase> {
  $ProfilesTable get profiles => attachedDatabase.profiles;
  $CardProgressTable get cardProgress => attachedDatabase.cardProgress;
  $ActivityLogTable get activityLog => attachedDatabase.activityLog;
  $RewardsTable get rewards => attachedDatabase.rewards;
  $OwnedItemsTable get ownedItems => attachedDatabase.ownedItems;
  $GameLevelsTable get gameLevels => attachedDatabase.gameLevels;
  ProgressDaoManager get managers => ProgressDaoManager(this);
}

class ProgressDaoManager {
  final _$ProgressDaoMixin _db;
  ProgressDaoManager(this._db);
  $$ProfilesTableTableManager get profiles =>
      $$ProfilesTableTableManager(_db.attachedDatabase, _db.profiles);
  $$CardProgressTableTableManager get cardProgress =>
      $$CardProgressTableTableManager(_db.attachedDatabase, _db.cardProgress);
  $$ActivityLogTableTableManager get activityLog =>
      $$ActivityLogTableTableManager(_db.attachedDatabase, _db.activityLog);
  $$RewardsTableTableManager get rewards =>
      $$RewardsTableTableManager(_db.attachedDatabase, _db.rewards);
  $$OwnedItemsTableTableManager get ownedItems =>
      $$OwnedItemsTableTableManager(_db.attachedDatabase, _db.ownedItems);
  $$GameLevelsTableTableManager get gameLevels =>
      $$GameLevelsTableTableManager(_db.attachedDatabase, _db.gameLevels);
}
