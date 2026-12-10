import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_kids_doodle/core/db/app_database.dart';
import 'package:smart_kids_doodle/core/db/profile_dao.dart';
import 'package:smart_kids_doodle/core/db/progress_dao.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/domain/profile_models.dart';
import 'package:smart_kids_doodle/core/progress/profile_repository.dart';
import 'package:smart_kids_doodle/core/progress/progress_service.dart';

void main() {
  late AppDatabase db;
  late ProfileRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = ProfileRepository(ProfileDao(db));
  });
  tearDown(() => db.close());

  Future<ChildProfile> make(String name, {DateTime? now}) => repo.create(
    nickname: name,
    avatar: 'bear',
    ageBand: AgeBand.kinder,
    now: now,
  );

  group('ProfileRepository', () {
    test('creates up to four profiles, the fifth is refused', () async {
      for (var i = 0; i < 4; i++) {
        await make('kid$i', now: DateTime.utc(2026, 1, 1, 0, 0, i));
      }
      await expectLater(make('kid5'), throwsA(isA<ProfileLimitReached>()));
      expect(await repo.all(), hasLength(4));
    });

    test('lists profiles in creation order and maps fields', () async {
      final a = await make('A', now: DateTime.utc(2026, 1, 1));
      await make('B', now: DateTime.utc(2026, 1, 2));
      final all = await repo.all();
      expect(all.map((p) => p.nickname), ['A', 'B']);
      expect(a.ageBand, AgeBand.kinder);
      expect(a.settings.voiceLocale, 'en');
      expect(a.settings.alphabetPacks, [ScriptId.latin]);
    });

    test('ensureDefault is idempotent', () async {
      final first = await repo.ensureDefault();
      final second = await repo.ensureDefault();
      expect(second.id, first.id);
      expect(await repo.all(), hasLength(1));
    });

    test('settings round-trip through JSON', () async {
      final p = await make('A');
      await repo.updateSettings(
        p.id,
        p.settings.copyWith(leftHanded: true, dailyLimitMin: 30),
      );
      final back = (await repo.byId(p.id))!;
      expect(back.settings.leftHanded, isTrue);
      expect(back.settings.dailyLimitMin, 30);
    });

    test('remembers the last used profile', () async {
      await make('A', now: DateTime.utc(2026, 1, 1));
      final b = await make('B', now: DateTime.utc(2026, 1, 2));
      expect(await repo.lastUsed(), isNull);
      await repo.markUsed(b.id);
      expect((await repo.lastUsed())!.id, b.id);
    });
  });

  group('ProgressService', () {
    ActivityResult result(String id, int stars, String profileId) =>
        ActivityResult(
          id: id,
          profileId: profileId,
          cardId: 'latin_A',
          step: StepType.freeTrace,
          activity: ActivityType.trace,
          stars: stars,
          accuracy: 80,
          durationSec: 12,
          playedAt: DateTime.utc(2026, 1, 1),
        );

    test('keeps the best stars and counts attempts', () async {
      final p = await make('A');
      final svc = ProgressService(ProgressDao(db));
      await svc.recordResult(result('1', 3, p.id));
      final o = await svc.recordResult(result('2', 1, p.id));
      expect(o.stars, 1);
      expect(o.bestStars, 3);
      expect(o.attempts, 2);
    });

    test('deleting a profile removes its progress', () async {
      final p = await make('A');
      await ProgressService(ProgressDao(db)).recordResult(result('1', 2, p.id));
      await repo.delete(p.id);
      expect(await db.select(db.cardProgress).get(), isEmpty);
      expect(await db.select(db.rewards).get(), isEmpty);
    });
  });
}
