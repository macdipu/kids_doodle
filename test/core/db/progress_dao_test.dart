import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_kids_doodle/core/db/app_database.dart';
import 'package:smart_kids_doodle/core/db/progress_dao.dart';

void main() {
  late AppDatabase db;
  late ProgressDao dao;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    dao = ProgressDao(db);
    await db
        .into(db.profiles)
        .insert(
          ProfilesCompanion.insert(
            id: 'p1',
            nickname: 'Kid',
            avatar: 'fox',
            ageBand: 'preK',
            createdAt: 0,
          ),
        );
  });
  tearDown(() => db.close());

  Future<CardProgressData> record(String id, int stars, int at) =>
      dao.recordResult(
        id: id,
        profileId: 'p1',
        activity: 'trace',
        stars: stars,
        durationSec: 10,
        playedAt: at,
        cardId: 'latin_A',
        step: 'freeTrace',
        accuracy: stars * 30.0,
      );

  test('keeps best stars, counts attempts, and sums reward stars', () async {
    await record('a', 2, 1000);
    final second = await record('b', 1, 2000);
    expect(second.bestStars, 2);
    expect(second.attempts, 2);
    expect(second.completedAt, 1000);

    final reward = await db.select(db.rewards).getSingle();
    expect(reward.totalStars, 3);
    expect(await db.select(db.activityLog).get(), hasLength(2));
  });

  test('a failed write rolls back the whole transaction', () async {
    await expectLater(
      dao.recordResult(
        id: 'x',
        profileId: 'p1',
        activity: 'trace',
        stars: 3,
        durationSec: 1,
        playedAt: 1,
      ),
      throwsStateError,
    );
    expect(await db.select(db.activityLog).get(), isEmpty);
    expect(await db.select(db.rewards).get(), isEmpty);
  });

  test('deleting a profile cascades to its progress', () async {
    await record('a', 3, 1);
    await (db.delete(db.profiles)..where((t) => t.id.equals('p1'))).go();
    expect(await db.select(db.cardProgress).get(), isEmpty);
  });
}
