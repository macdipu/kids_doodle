// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'screen_time_dao.dart';

// ignore_for_file: type=lint
mixin _$ScreenTimeDaoMixin on DatabaseAccessor<AppDatabase> {
  $ProfilesTable get profiles => attachedDatabase.profiles;
  $ScreenTimeTable get screenTime => attachedDatabase.screenTime;
  ScreenTimeDaoManager get managers => ScreenTimeDaoManager(this);
}

class ScreenTimeDaoManager {
  final _$ScreenTimeDaoMixin _db;
  ScreenTimeDaoManager(this._db);
  $$ProfilesTableTableManager get profiles =>
      $$ProfilesTableTableManager(_db.attachedDatabase, _db.profiles);
  $$ScreenTimeTableTableManager get screenTime =>
      $$ScreenTimeTableTableManager(_db.attachedDatabase, _db.screenTime);
}
