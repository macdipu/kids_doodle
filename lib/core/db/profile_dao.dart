import 'package:drift/drift.dart';
import 'package:smart_kids_doodle/core/db/app_database.dart';
import 'package:smart_kids_doodle/core/db/tables.dart';

part 'profile_dao.g.dart';

@DriftAccessor(tables: [Profiles, AppMeta])
class ProfileDao extends DatabaseAccessor<AppDatabase> with _$ProfileDaoMixin {
  ProfileDao(super.db);

  SimpleSelectStatement<$ProfilesTable, Profile> _ordered() => select(profiles)
    ..orderBy([
      (t) => OrderingTerm.asc(t.sortOrder),
      (t) => OrderingTerm.asc(t.createdAt),
    ]);

  Future<List<Profile>> all() => _ordered().get();

  Stream<List<Profile>> watchAll() => _ordered().watch();

  Future<Profile?> byId(String id) =>
      (select(profiles)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<int> count() async => (await all()).length;

  Future<void> insertProfile(ProfilesCompanion row) =>
      into(profiles).insert(row);

  Future<void> deleteById(String id) =>
      (delete(profiles)..where((t) => t.id.equals(id))).go();

  Future<void> touch(String id, int at) =>
      (update(profiles)..where((t) => t.id.equals(id))).write(
        ProfilesCompanion(lastUsedAt: Value(at)),
      );

  Future<void> setSettings(String id, String json) =>
      (update(profiles)..where((t) => t.id.equals(id))).write(
        ProfilesCompanion(settingsJson: Value(json)),
      );

  Future<void> setAgeBand(String id, String ageBand) =>
      (update(profiles)..where((t) => t.id.equals(id))).write(
        ProfilesCompanion(ageBand: Value(ageBand)),
      );

  Future<String?> meta(String key) async {
    final row = await (select(
      appMeta,
    )..where((t) => t.key.equals(key))).getSingleOrNull();
    return row?.value;
  }

  Future<void> setMeta(String key, String value) => into(appMeta)
      .insertOnConflictUpdate(AppMetaCompanion.insert(key: key, value: value));
}
