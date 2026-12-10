import 'package:drift/drift.dart';
import 'package:smart_kids_doodle/core/db/app_database.dart';
import 'package:smart_kids_doodle/core/db/tables.dart';

part 'progress_dao.g.dart';

@DriftAccessor(tables: [CardProgress, ActivityLog, Rewards])
class ProgressDao extends DatabaseAccessor<AppDatabase>
    with _$ProgressDaoMixin {
  ProgressDao(super.db);

  /// Records one finished activity in a single transaction: keeps the best
  /// result per (profile, card, step), appends to the log and adds stars.
  Future<CardProgressData> recordResult({
    required String id,
    required String profileId,
    required String activity,
    required int stars,
    required int durationSec,
    required int playedAt,
    String? cardId,
    String? step,
    String? gameId,
    double? accuracy,
  }) {
    return transaction(() async {
      await into(activityLog).insert(
        ActivityLogCompanion.insert(
          id: id,
          profileId: profileId,
          activity: activity,
          stars: stars,
          durationSec: durationSec,
          playedAt: playedAt,
          cardId: Value(cardId),
          step: Value(step),
          gameId: Value(gameId),
          accuracy: Value(accuracy),
        ),
      );

      final reward = await (select(
        rewards,
      )..where((t) => t.profileId.equals(profileId))).getSingleOrNull();
      if (reward == null) {
        await into(rewards).insert(
          RewardsCompanion.insert(
            profileId: profileId,
            totalStars: Value(stars),
            spendableStars: Value(stars),
          ),
        );
      } else {
        await (update(
          rewards,
        )..where((t) => t.profileId.equals(profileId))).write(
          RewardsCompanion(
            totalStars: Value(reward.totalStars + stars),
            spendableStars: Value(reward.spendableStars + stars),
          ),
        );
      }

      if (cardId == null || step == null) {
        throw StateError('cardId and step are required to track progress');
      }
      final existing =
          await (select(cardProgress)..where(
                (t) =>
                    t.profileId.equals(profileId) &
                    t.cardId.equals(cardId) &
                    t.step.equals(step),
              ))
              .getSingleOrNull();
      final best = existing == null || stars > existing.bestStars;
      final row = CardProgressCompanion(
        profileId: Value(profileId),
        cardId: Value(cardId),
        step: Value(step),
        bestStars: Value(best ? stars : existing.bestStars),
        bestAccuracy: Value(best ? accuracy : existing.bestAccuracy),
        attempts: Value((existing?.attempts ?? 0) + 1),
        completedAt: Value(existing?.completedAt ?? playedAt),
        updatedAt: Value(playedAt),
      );
      await into(cardProgress).insertOnConflictUpdate(row);
      return await (select(cardProgress)..where(
            (t) =>
                t.profileId.equals(profileId) &
                t.cardId.equals(cardId) &
                t.step.equals(step),
          ))
          .getSingle();
    });
  }
}
