import 'package:drift/drift.dart';
import 'package:smart_kids_doodle/core/db/app_database.dart';
import 'package:smart_kids_doodle/core/db/tables.dart';

part 'screen_time_dao.g.dart';

@DriftAccessor(tables: [ScreenTime])
class ScreenTimeDao extends DatabaseAccessor<AppDatabase>
    with _$ScreenTimeDaoMixin {
  ScreenTimeDao(super.db);

  Future<int> seconds(String profileId, String day) async {
    final row =
        await (select(screenTime)
              ..where((t) => t.profileId.equals(profileId) & t.day.equals(day)))
            .getSingleOrNull();
    return row?.seconds ?? 0;
  }

  Future<void> add(String profileId, String day, int seconds) =>
      transaction(() async {
        final current = await this.seconds(profileId, day);
        await into(screenTime).insertOnConflictUpdate(
          ScreenTimeCompanion.insert(
            profileId: profileId,
            day: day,
            seconds: Value(current + seconds),
          ),
        );
      });
}
