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

    test(
      'finishing free trace grants the sticker once, in the same commit',
      () async {
        final p = await make('A');
        final svc = ProgressService(ProgressDao(db));
        ActivityResult free(String id, String card, StepType step) =>
            ActivityResult(
              id: id,
              profileId: p.id,
              cardId: card,
              step: step,
              activity: ActivityType.trace,
              stars: 2,
              durationSec: 1,
              playedAt: DateTime.utc(2026),
            );

        final dot = await svc.recordResult(
          free('1', 'latin_A', StepType.dotTrace),
        );
        expect(dot.stickerId, isNull);
        expect(await svc.stickers(p.id), isEmpty);

        final first = await svc.recordResult(
          free('2', 'latin_A', StepType.freeTrace),
        );
        expect(first.stickerId, 'sticker_latin_A');
        expect(first.newSticker, isTrue);
        final again = await svc.recordResult(
          free('3', 'latin_A', StepType.freeTrace),
        );
        expect(again.newSticker, isFalse);
        expect(await svc.stickers(p.id), {'latin_A'});
        expect(await svc.totalStars(p.id), 6);
      },
    );

    test('stepStars and starsByCard summarise completed steps', () async {
      final p = await make('A');
      final svc = ProgressService(ProgressDao(db));
      Future<void> rec(String id, String card, StepType step, int stars) =>
          svc.recordResult(
            ActivityResult(
              id: id,
              profileId: p.id,
              cardId: card,
              step: step,
              activity: ActivityType.trace,
              stars: stars,
              durationSec: 1,
              playedAt: DateTime.utc(2026),
            ),
          );
      await rec('1', 'latin_A', StepType.meet, 1);
      await rec('2', 'latin_A', StepType.freeTrace, 3);
      await rec('3', 'latin_B', StepType.meet, 1);
      expect(await svc.stepStars(p.id, 'latin_A'), {
        StepType.meet: 1,
        StepType.freeTrace: 3,
      });
      expect(await svc.starsByCard(p.id), {'latin_A': 3, 'latin_B': 1});
      expect(await svc.stepStars(p.id, 'latin_Z'), isEmpty);
      expect(await svc.starsByCardForStep(p.id, StepType.meet), {
        'latin_A': 1,
        'latin_B': 1,
      });
      expect(await svc.starsByCardForStep(p.id, StepType.freeTrace), {
        'latin_A': 3,
      });
      expect(await svc.starsByCardForStep(p.id, StepType.color), isEmpty);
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
