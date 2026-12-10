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
  factory AppDatabase.open() =>
      AppDatabase(driftDatabase(name: 'smart_kids_doodle'));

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
