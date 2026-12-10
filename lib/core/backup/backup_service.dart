import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart';
import 'package:smart_kids_doodle/core/db/app_database.dart';

/// Why a backup could not be used. [message] is for the Parent Zone only.
sealed class BackupException implements Exception {
  const BackupException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Not a backup from this app, or damaged.
class BackupInvalid extends BackupException {
  const BackupInvalid()
    : super('This file is not a valid Smart Kids Doodle backup.');
}

/// Made by a newer version of the app (FR-BAK-02).
class BackupTooNew extends BackupException {
  const BackupTooNew()
    : super('This backup was made by a newer version. Update the app first.');
}

class BackupSummary {
  const BackupSummary({required this.profiles, required this.artworks});

  final int profiles;
  final int artworks;
}

/// Export and import of everything a family has on this device (FR-BAK-01/02):
/// profiles, progress, rewards, screen time and artwork, as one .zip.
///
/// Layout: `manifest.json`, `data.json` (rows by table) and `artwork/<id>.png`
/// (the preview images). Importing replaces the current data.
class BackupService {
  BackupService(this._db, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  static const app = 'smart_kids_doodle';
  static const lastBackupKey = 'last_backup_at';

  final AppDatabase _db;
  final DateTime Function() _now;

  Future<Uint8List> export() async {
    final data = <String, Object?>{
      'profiles': [
        for (final r in await _db.select(_db.profiles).get()) r.toJson(),
      ],
      'cardProgress': [
        for (final r in await _db.select(_db.cardProgress).get()) r.toJson(),
      ],
      'activityLog': [
        for (final r in await _db.select(_db.activityLog).get()) r.toJson(),
      ],
      'gameLevels': [
        for (final r in await _db.select(_db.gameLevels).get()) r.toJson(),
      ],
      'rewards': [
        for (final r in await _db.select(_db.rewards).get()) r.toJson(),
      ],
      'ownedItems': [
        for (final r in await _db.select(_db.ownedItems).get()) r.toJson(),
      ],
      'screenTime': [
        for (final r in await _db.select(_db.screenTime).get()) r.toJson(),
      ],
    };
    final archive = Archive();
    final artworks = await _db.select(_db.artworks).get();
    final artworkJson = <Map<String, Object?>>[];
    for (final a in artworks) {
      artworkJson.add({
        'id': a.id,
        'profileId': a.profileId,
        'pageId': a.pageId,
        'kind': a.kind,
        'dataJson': a.dataJson,
        'createdAt': a.createdAt,
        'updatedAt': a.updatedAt,
      });
      archive.addFile(
        ArchiveFile('artwork/${a.id}.png', a.thumbPng.length, a.thumbPng),
      );
    }
    data['artworks'] = artworkJson;

    final manifest = {
      'app': app,
      'schemaVersion': _db.schemaVersion,
      'createdAt': _now().toUtc().toIso8601String(),
      'profiles': (data['profiles']! as List).length,
      'artworks': artworks.length,
    };
    void add(String name, Object json) {
      final bytes = utf8.encode(jsonEncode(json));
      archive.addFile(ArchiveFile(name, bytes.length, bytes));
    }

    add('manifest.json', manifest);
    add('data.json', data);
    return Uint8List.fromList(ZipEncoder().encode(archive));
  }

  /// Records that the parent saved the exported file (for the reminder,
  /// FR-BAK-03). Call it only after the file was really handed over.
  Future<void> markBackedUp() => _db
      .into(_db.appMeta)
      .insertOnConflictUpdate(
        AppMetaCompanion.insert(
          key: lastBackupKey,
          value: _now().toUtc().millisecondsSinceEpoch.toString(),
        ),
      );

  /// Replaces all data with the backup's. Throws [BackupException] and
  /// changes nothing when the file cannot be used.
  Future<BackupSummary> import(Uint8List bytes) async {
    final Archive archive;
    final Map<String, dynamic> manifest;
    final Map<String, dynamic> data;
    try {
      archive = ZipDecoder().decodeBytes(bytes);
      manifest = _json(archive, 'manifest.json');
      data = _json(archive, 'data.json');
    } on BackupException {
      rethrow;
    } on Object {
      throw const BackupInvalid();
    }
    if (manifest['app'] != app || manifest['schemaVersion'] is! int) {
      throw const BackupInvalid();
    }
    if ((manifest['schemaVersion'] as int) > _db.schemaVersion) {
      throw const BackupTooNew();
    }

    // Parse everything before touching the database, so a damaged file
    // leaves the current data alone.
    final List<ProfilesCompanion> profiles;
    final List<CardProgressCompanion> progress;
    final List<ActivityLogCompanion> log;
    final List<GameLevelsCompanion> levels;
    final List<RewardsCompanion> rewards;
    final List<OwnedItemsCompanion> items;
    final List<ScreenTimeCompanion> screenTime;
    final List<ArtworksCompanion> artworks;
    try {
      List<Map<String, dynamic>> rows(String key) =>
          ((data[key] as List?) ?? const []).cast<Map<String, dynamic>>();
      profiles = [
        for (final r in rows('profiles')) Profile.fromJson(r).toCompanion(true),
      ];
      progress = [
        for (final r in rows('cardProgress'))
          CardProgressData.fromJson(r).toCompanion(true),
      ];
      log = [
        for (final r in rows('activityLog'))
          ActivityLogData.fromJson(r).toCompanion(true),
      ];
      levels = [
        for (final r in rows('gameLevels'))
          GameLevel.fromJson(r).toCompanion(true),
      ];
      rewards = [
        for (final r in rows('rewards')) Reward.fromJson(r).toCompanion(true),
      ];
      items = [
        for (final r in rows('ownedItems'))
          OwnedItem.fromJson(r).toCompanion(true),
      ];
      screenTime = [
        for (final r in rows('screenTime'))
          ScreenTimeData.fromJson(r).toCompanion(true),
      ];
      artworks = [
        for (final r in rows('artworks'))
          ArtworksCompanion.insert(
            id: r['id'] as String,
            profileId: r['profileId'] as String,
            pageId: Value(r['pageId'] as String?),
            kind: r['kind'] as String,
            dataJson: r['dataJson'] as String,
            thumbPng: _file(archive, 'artwork/${r['id']}.png'),
            createdAt: r['createdAt'] as int,
            updatedAt: r['updatedAt'] as int,
          ),
      ];
    } on Object {
      throw const BackupInvalid();
    }

    await _db.transaction(() async {
      // Children cascade to everything that belongs to them.
      await _db.delete(_db.profiles).go();
      await _db.batch((b) {
        b
          ..insertAll(_db.profiles, profiles)
          ..insertAll(_db.cardProgress, progress)
          ..insertAll(_db.activityLog, log)
          ..insertAll(_db.gameLevels, levels)
          ..insertAll(_db.rewards, rewards)
          ..insertAll(_db.ownedItems, items)
          ..insertAll(_db.screenTime, screenTime)
          ..insertAll(_db.artworks, artworks);
      });
      // The active child may no longer exist.
      await (_db.delete(
        _db.appMeta,
      )..where((t) => t.key.equals('last_profile_id'))).go();
    });
    return BackupSummary(profiles: profiles.length, artworks: artworks.length);
  }

  Future<DateTime?> lastBackupAt() async {
    final row = await (_db.select(
      _db.appMeta,
    )..where((t) => t.key.equals(lastBackupKey))).getSingleOrNull();
    final ms = int.tryParse(row?.value ?? '');
    return ms == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);
  }

  Map<String, dynamic> _json(Archive a, String name) {
    final decoded = jsonDecode(utf8.decode(_file(a, name)));
    if (decoded is! Map<String, dynamic>) throw const BackupInvalid();
    return decoded;
  }

  Uint8List _file(Archive a, String name) {
    final f = a.findFile(name);
    if (f == null) throw const BackupInvalid();
    return Uint8List.fromList(f.content as List<int>);
  }
}
