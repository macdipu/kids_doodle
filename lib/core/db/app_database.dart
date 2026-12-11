import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:smart_kids_doodle/core/db/tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Profiles,
    CardProgress,
    ActivityLog,
    GameLevels,
    Artworks,
    Rewards,
    OwnedItems,
    ScreenTime,
    InstalledPacks,
    AppMeta,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  /// Production database: native SQLite, or SQLite-WASM on web.
  ///
  /// On the web both files are served from `web/` next to the app, never
  /// from a CDN (ADR-065): `sqlite3.wasm` from the sqlite3 package's GitHub
  /// release and `drift_worker.js` compiled from `tool/drift_worker.dart`
  /// by `tool/build_web.dart`. Native platforms ignore [webOptions].
  factory AppDatabase.open() =>
      AppDatabase(driftDatabase(name: 'smart_kids_doodle', web: webOptions));

  /// Where the web build finds SQLite and the drift worker (relative to the
  /// page, so it works under any `--base-href`).
  static final DriftWebOptions webOptions = DriftWebOptions(
    sqlite3Wasm: Uri.parse('sqlite3.wasm'),
    driftWorker: Uri.parse('drift_worker.js'),
  );

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
      // Keep the activity log to 365 days.
      final cutoff = DateTime.now()
          .toUtc()
          .subtract(const Duration(days: 365))
          .millisecondsSinceEpoch;
      await (delete(
        activityLog,
      )..where((t) => t.playedAt.isSmallerThanValue(cutoff))).go();
    },
  );
}
