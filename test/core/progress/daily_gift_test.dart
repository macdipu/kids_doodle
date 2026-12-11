import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_kids_doodle/core/db/app_database.dart';
import 'package:smart_kids_doodle/core/db/progress_dao.dart';
import 'package:smart_kids_doodle/core/progress/progress_service.dart';

void main() {
  late AppDatabase db;
  late ProgressService service;
  late DateTime now;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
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
    now = DateTime(2026, 12, 11, 9);
    service = ProgressService(ProgressDao(db), clock: () => now);
  });

  tearDown(() => db.close());

  test('first open of the day grants the stars', () async {
    expect(await service.dailyGiftReady('p1'), isTrue);
    expect(await service.openDailyGift('p1'), ProgressService.dailyGiftStars);
    expect(await service.totalStars('p1'), ProgressService.dailyGiftStars);
    final row = await ProgressDao(db).rewardsFor('p1');
    expect(row!.spendableStars, ProgressService.dailyGiftStars);
    expect(row.lastDailyGift, 20261211);
    expect(await service.dailyGiftReady('p1'), isFalse);
  });

  test('a second open the same day is blocked and changes nothing', () async {
    await service.openDailyGift('p1');
    now = DateTime(2026, 12, 11, 23, 59);
    expect(await service.openDailyGift('p1'), isNull);
    expect(await service.totalStars('p1'), ProgressService.dailyGiftStars);
  });

  test('the next local day grants again, adding to earned stars', () async {
    await db
        .into(db.rewards)
        .insert(
          RewardsCompanion.insert(
            profileId: 'p1',
            totalStars: const Value(10),
            spendableStars: const Value(4),
          ),
        );
    await service.openDailyGift('p1');
    now = DateTime(2026, 12, 12, 0, 1); // just past local midnight
    expect(await service.dailyGiftReady('p1'), isTrue);
    expect(await service.openDailyGift('p1'), ProgressService.dailyGiftStars);
    final row = await ProgressDao(db).rewardsFor('p1');
    expect(row!.totalStars, 10 + 2 * ProgressService.dailyGiftStars);
    expect(row.spendableStars, 4 + 2 * ProgressService.dailyGiftStars);
    expect(row.lastDailyGift, 20261212);
  });

  test('each child has their own gift', () async {
    await service.openDailyGift('p1');
    expect(await service.dailyGiftReady('p1'), isFalse);
    expect(await service.dailyGiftReady('p2'), isTrue);
    expect(await service.openDailyGift('p2'), ProgressService.dailyGiftStars);
    expect(await service.openDailyGift('p2'), isNull);
    expect(await service.totalStars('p1'), ProgressService.dailyGiftStars);
  });

  test('gift day is the local calendar date', () {
    expect(ProgressService.giftDay(DateTime(2026, 1, 2, 23, 59)), 20260102);
    expect(ProgressService.giftDay(DateTime(2026, 1, 3)), 20260103);
    final utc = DateTime.utc(2026, 6, 1, 12);
    final local = utc.toLocal();
    expect(
      ProgressService.giftDay(utc),
      local.year * 10000 + local.month * 100 + local.day,
    );
  });
}
