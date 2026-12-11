import 'package:drift/drift.dart';
import 'package:smart_kids_doodle/core/db/app_database.dart';
import 'package:smart_kids_doodle/core/db/tables.dart';

part 'progress_dao.g.dart';

@DriftAccessor(
  tables: [CardProgress, ActivityLog, Rewards, OwnedItems, GameLevels],
)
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

  Future<List<CardProgressData>> progressForCard(
    String profileId,
    String cardId,
  ) =>
      (select(cardProgress)..where(
            (t) => t.profileId.equals(profileId) & t.cardId.equals(cardId),
          ))
          .get();

  Future<List<CardProgressData>> progressForProfile(String profileId) =>
      (select(cardProgress)..where((t) => t.profileId.equals(profileId))).get();

  /// Log rows for the report, newest first, from [since] (UTC epoch ms).
  Future<List<ActivityLogData>> logSince(String profileId, int since) =>
      (select(activityLog)
            ..where(
              (t) =>
                  t.profileId.equals(profileId) &
                  t.playedAt.isBiggerOrEqualValue(since),
            )
            ..orderBy([(t) => OrderingTerm.desc(t.playedAt)]))
          .get();

  Future<List<ActivityLogData>> recentLog(String profileId, int limit) =>
      (select(activityLog)
            ..where((t) => t.profileId.equals(profileId))
            ..orderBy([(t) => OrderingTerm.desc(t.playedAt)])
            ..limit(limit))
          .get();

  /// Stored difficulty level of [gameId] for the child, or null if never set.
  Future<int?> gameLevel(String profileId, String gameId) async {
    final row =
        await (select(gameLevels)..where(
              (t) => t.profileId.equals(profileId) & t.gameId.equals(gameId),
            ))
            .getSingleOrNull();
    return row?.level;
  }

  Future<void> setGameLevel(
    String profileId,
    String gameId,
    int level,
    int at,
  ) => into(gameLevels).insertOnConflictUpdate(
    GameLevelsCompanion.insert(
      profileId: profileId,
      gameId: gameId,
      level: Value(level),
      updatedAt: at,
    ),
  );

  /// Gives [profileId] an item once. Returns true only the first time.
  Future<bool> grantItem({
    required String profileId,
    required String itemId,
    required String kind,
    required int at,
  }) {
    // Check first: with insert-or-ignore drift still returns a row id, so it
    // cannot tell a new row from an ignored one.
    return transaction(() async {
      final existing =
          await (select(ownedItems)..where(
                (t) => t.profileId.equals(profileId) & t.itemId.equals(itemId),
              ))
              .getSingleOrNull();
      if (existing != null) return false;
      await into(ownedItems).insert(
        OwnedItemsCompanion.insert(
          profileId: profileId,
          itemId: itemId,
          kind: kind,
          acquiredAt: at,
        ),
      );
      return true;
    });
  }

  Future<List<OwnedItem>> ownedItemsOfKind(String profileId, String kind) =>
      (select(ownedItems)
            ..where((t) => t.profileId.equals(profileId) & t.kind.equals(kind)))
          .get();

  /// Opens the daily gift for local [day] (`yyyyMMdd`): adds [stars] and
  /// stores the day. Returns false, changing nothing, if [day] was already
  /// stored (FR-RWD-04).
  Future<bool> openDailyGift({
    required String profileId,
    required int day,
    required int stars,
  }) {
    return transaction(() async {
      final reward = await rewardsFor(profileId);
      if (reward == null) {
        await into(rewards).insert(
          RewardsCompanion.insert(
            profileId: profileId,
            totalStars: Value(stars),
            spendableStars: Value(stars),
            lastDailyGift: Value(day),
          ),
        );
        return true;
      }
      if (reward.lastDailyGift == day) return false;
      await (update(
        rewards,
      )..where((t) => t.profileId.equals(profileId))).write(
        RewardsCompanion(
          totalStars: Value(reward.totalStars + stars),
          spendableStars: Value(reward.spendableStars + stars),
          lastDailyGift: Value(day),
        ),
      );
      return true;
    });
  }

  /// Takes [stars] from the child's spendable stars (the total earned stays).
  /// Returns false, changing nothing, when there are not enough.
  Future<bool> spendStars(String profileId, int stars) {
    return transaction(() async {
      final reward = await rewardsFor(profileId);
      if (reward == null || reward.spendableStars < stars) return false;
      await (update(
        rewards,
      )..where((t) => t.profileId.equals(profileId))).write(
        RewardsCompanion(spendableStars: Value(reward.spendableStars - stars)),
      );
      return true;
    });
  }

  /// Stores what Doodle wears (`rewards.equipped_json`), creating the
  /// rewards row if the child has none yet.
  Future<void> setEquippedJson(String profileId, String json) {
    return transaction(() async {
      if (await rewardsFor(profileId) == null) {
        await into(rewards).insert(
          RewardsCompanion.insert(
            profileId: profileId,
            equippedJson: Value(json),
          ),
        );
        return;
      }
      await (update(rewards)..where((t) => t.profileId.equals(profileId)))
          .write(RewardsCompanion(equippedJson: Value(json)));
    });
  }

  Future<Reward?> rewardsFor(String profileId) => (select(
    rewards,
  )..where((t) => t.profileId.equals(profileId))).getSingleOrNull();
}
