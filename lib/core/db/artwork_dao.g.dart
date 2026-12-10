// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'artwork_dao.dart';

// ignore_for_file: type=lint
mixin _$ArtworkDaoMixin on DatabaseAccessor<AppDatabase> {
  $ProfilesTable get profiles => attachedDatabase.profiles;
  $ArtworksTable get artworks => attachedDatabase.artworks;
  ArtworkDaoManager get managers => ArtworkDaoManager(this);
}

class ArtworkDaoManager {
  final _$ArtworkDaoMixin _db;
  ArtworkDaoManager(this._db);
  $$ProfilesTableTableManager get profiles =>
      $$ProfilesTableTableManager(_db.attachedDatabase, _db.profiles);
  $$ArtworksTableTableManager get artworks =>
      $$ArtworksTableTableManager(_db.attachedDatabase, _db.artworks);
}
