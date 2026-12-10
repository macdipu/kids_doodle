import 'package:smart_kids_doodle/core/content/pack_info.dart';
import 'package:smart_kids_doodle/core/db/app_database.dart';

/// Tracks which packs are installed. In v1.0 every pack is bundled with the
/// app, so "install" only records the bundled pack in `installed_packs`.
/// Downloads, removal and verification arrive with v1.x language packs.
class PackManager {
  PackManager(this._db, this._bundled);

  final AppDatabase _db;
  final List<PackInfo> _bundled;

  List<PackInfo> available() => List.unmodifiable(_bundled);

  Future<List<InstalledPack>> installed() =>
      _db.select(_db.installedPacks).get();

  /// Records every bundled pack that is missing or older than the bundle.
  Future<void> ensureBundledInstalled({DateTime? now}) async {
    final at = (now ?? DateTime.now()).toUtc().millisecondsSinceEpoch;
    await _db.transaction(() async {
      for (final p in _bundled) {
        await _db
            .into(_db.installedPacks)
            .insertOnConflictUpdate(
              InstalledPacksCompanion.insert(
                packId: p.id,
                version: p.version,
                installedAt: at,
              ),
            );
      }
    });
  }
}
