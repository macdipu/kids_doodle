import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_kids_doodle/core/db/app_database.dart';
import 'package:smart_kids_doodle/core/db/progress_dao.dart';
import 'package:smart_kids_doodle/core/progress/progress_service.dart';

void main() {
  test('game level is per child and game, and updates in place', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    for (final id in ['p1', 'p2']) {
      await db
          .into(db.profiles)
          .insert(
            ProfilesCompanion.insert(
              id: id,
              nickname: id,
              avatar: 'fox',
              ageBand: 'preK',
              createdAt: 0,
            ),
          );
    }
    final service = ProgressService(ProgressDao(db));
    expect(await service.gameLevel('p1', 'shape_sorter'), isNull);
    await service.saveGameLevel('p1', 'shape_sorter', 2);
    await service.saveGameLevel('p1', 'shape_sorter', 3);
    await service.saveGameLevel('p2', 'shape_sorter', 1);
    expect(await service.gameLevel('p1', 'shape_sorter'), 3);
    expect(await service.gameLevel('p2', 'shape_sorter'), 1);
    expect(await service.gameLevel('p1', 'other_game'), isNull);
  });
}
