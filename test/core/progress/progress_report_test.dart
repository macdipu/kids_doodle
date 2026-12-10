import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_kids_doodle/core/db/app_database.dart';
import 'package:smart_kids_doodle/core/db/progress_dao.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/domain/profile_models.dart';
import 'package:smart_kids_doodle/core/progress/progress_report.dart';
import 'package:smart_kids_doodle/core/progress/progress_service.dart';

void main() {
  final now = DateTime(2026, 12, 10, 15);

  group('buildProgressReport', () {
    test('buckets play time by local day, oldest first', () {
      final r = buildProgressReport(
        progress: const [],
        log: [
          LogRow(
            activity: ActivityType.trace,
            stars: 3,
            durationSec: 60,
            playedAt: DateTime(2026, 12, 10, 9),
          ),
          LogRow(
            activity: ActivityType.trace,
            stars: 2,
            durationSec: 30,
            playedAt: DateTime(2026, 12, 10, 11),
          ),
          LogRow(
            activity: ActivityType.coloring,
            stars: 3,
            durationSec: 120,
            playedAt: DateTime(2026, 12, 8, 10),
          ),
          // Older than a week: not in the chart.
          LogRow(
            activity: ActivityType.coloring,
            stars: 3,
            durationSec: 999,
            playedAt: DateTime(2026, 11, 20),
          ),
        ],
        totalStars: 8,
        stickers: 1,
        now: now,
      );
      expect(r.lastDays, hasLength(7));
      expect(r.lastDays.last.day, DateTime(2026, 12, 10));
      expect(r.lastDays.last.seconds, 90);
      expect(r.lastDays[4].seconds, 120); // Dec 8
      expect(r.secondsThisWeek, 210);
      expect(r.recent.first.playedAt, DateTime(2026, 12, 10, 11));
    });

    test('counts steps, cards tried and flags low results', () {
      final r = buildProgressReport(
        progress: const [
          ProgressRow(cardId: 'latin_A', step: StepType.meet, bestStars: 1),
          ProgressRow(
            cardId: 'latin_A',
            step: StepType.freeTrace,
            bestStars: 3,
            bestAccuracy: 95,
          ),
          ProgressRow(
            cardId: 'latin_B',
            step: StepType.dotTrace,
            bestStars: 1,
            bestAccuracy: 52,
          ),
        ],
        log: const [],
        totalStars: 5,
        stickers: 1,
        now: now,
      );
      expect(r.cardsTried, 2);
      expect(r.stepsDone[StepType.meet], 1);
      expect(r.stepsDone[StepType.dotTrace], 1);
      // Meet at 1 star is normal; a 1-star trace needs practice.
      expect(r.needsPractice.map((p) => p.cardId), ['latin_B']);
      expect(r.needsPractice.single.accuracy, 52);
    });
  });

  test('ProgressService.report reads the real database', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final service = ProgressService(ProgressDao(db));
    await db
        .into(db.profiles)
        .insert(
          ProfilesCompanion.insert(
            id: 'p1',
            nickname: 'Mia',
            avatar: 'fox',
            ageBand: 'preK',
            createdAt: 0,
          ),
        );
    Future<void> record(StepType step, int stars, DateTime at) =>
        service.recordResult(
          ActivityResult(
            id: 'r${at.microsecondsSinceEpoch}${step.name}',
            profileId: 'p1',
            cardId: 'latin_A',
            step: step,
            activity: ActivityType.trace,
            stars: stars,
            durationSec: 45,
            playedAt: at.toUtc(),
          ),
        );
    await record(StepType.dotTrace, 1, DateTime(2026, 12, 9, 10));
    await record(StepType.freeTrace, 3, DateTime(2026, 12, 10, 10));

    final r = await service.report('p1', now: now);
    expect(r.totalStars, 4);
    expect(r.stickers, 1); // free trace grants the sticker
    expect(r.cardsTried, 1);
    expect(r.secondsThisWeek, 90);
    expect(r.recent, hasLength(2));
    expect(r.needsPractice.single.step, StepType.dotTrace);
  });
}
