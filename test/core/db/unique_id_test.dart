import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_kids_doodle/core/db/app_database.dart';
import 'package:smart_kids_doodle/core/db/profile_dao.dart';
import 'package:smart_kids_doodle/core/db/unique_id.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/progress/profile_repository.dart';

void main() {
  test('ids made in the same tick differ', () {
    final at = DateTime.utc(2026, 12, 11);
    final ids = {for (var i = 0; i < 100; i++) uniqueId('r', at)};
    expect(ids, hasLength(100));
    expect(ids.first, startsWith('r${at.microsecondsSinceEpoch}_'));
  });

  test('two profiles created at the same moment both save', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = ProfileRepository(ProfileDao(db));
    final at = DateTime.utc(2026, 12, 11);
    final a = await repo.create(
      nickname: 'Ann',
      avatar: 'fox',
      ageBand: AgeBand.preK,
      now: at,
    );
    final b = await repo.create(
      nickname: 'Bo',
      avatar: 'owl',
      ageBand: AgeBand.kinder,
      now: at,
    );
    expect(a.id, isNot(b.id));
    expect(await repo.all(), hasLength(2));
  });
}
