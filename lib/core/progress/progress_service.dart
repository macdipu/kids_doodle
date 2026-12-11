import 'package:smart_kids_doodle/core/db/progress_dao.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/domain/profile_models.dart';
import 'package:smart_kids_doodle/core/progress/progress_report.dart';

class CompletionOutcome {
  const CompletionOutcome({
    required this.stars,
    required this.bestStars,
    required this.attempts,
    this.stickerId,
    this.newSticker = false,
  });

  /// Stars earned by this attempt.
  final int stars;

  /// Best stars ever for this card and step.
  final int bestStars;
  final int attempts;

  /// Sticker tied to this completion, if any (see [ProgressService.stickerFor]).
  final String? stickerId;

  /// True when [stickerId] was won just now (first time).
  final bool newSticker;
}

/// Records finished activities. One transaction updates progress, the
/// activity log and reward stars (docs/ARCHITECTURE.md → completion sequence).
class ProgressService {
  ProgressService(this._dao, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final ProgressDao _dao;

  /// Source of "now" for the daily gift, so tests can move the day.
  final DateTime Function() _clock;

  static const stickerKind = 'sticker';

  /// Stars in the daily gift (FR-RWD-04, ADR-048).
  static const dailyGiftStars = 3;

  /// Local calendar day of [t] as `yyyyMMdd` (the `rewards.last_daily_gift`
  /// value), so the gift renews at local midnight.
  static int giftDay(DateTime t) {
    final l = t.toLocal();
    return l.year * 10000 + l.month * 100 + l.day;
  }

  /// True when the child has not opened today's gift yet.
  Future<bool> dailyGiftReady(String profileId) async =>
      (await _dao.rewardsFor(profileId))?.lastDailyGift != giftDay(_clock());

  /// Opens today's gift: adds [dailyGiftStars] and marks the day, in one
  /// transaction. Returns the stars given, or null when today's gift was
  /// already opened (the second open is blocked).
  Future<int?> openDailyGift(String profileId) async {
    final opened = await _dao.openDailyGift(
      profileId: profileId,
      day: giftDay(_clock()),
      stars: dailyGiftStars,
    );
    return opened ? dailyGiftStars : null;
  }

  /// Sticker id for a card. A card's sticker is won by whichever comes first:
  /// finishing free trace or finishing Play (FR-RWD-02, ADR-013).
  static String stickerFor(String cardId) => 'sticker_$cardId';

  static String? cardOfSticker(String stickerId) =>
      stickerId.startsWith('sticker_') ? stickerId.substring(8) : null;

  Future<CompletionOutcome> recordResult(ActivityResult r) {
    final stickerId =
        (r.step == StepType.freeTrace || r.step == StepType.play) &&
            r.cardId != null
        ? stickerFor(r.cardId!)
        : null;
    final at = r.playedAt.toUtc().millisecondsSinceEpoch;
    // Progress, log, stars and sticker commit together or not at all.
    return _dao.attachedDatabase.transaction(() async {
      final row = await _dao.recordResult(
        id: r.id,
        profileId: r.profileId,
        activity: r.activity.name,
        stars: r.stars,
        durationSec: r.durationSec,
        playedAt: at,
        cardId: r.cardId,
        step: r.step?.name,
        gameId: r.gameId,
        accuracy: r.accuracy,
      );
      final isNew =
          stickerId != null &&
          await _dao.grantItem(
            profileId: r.profileId,
            itemId: stickerId,
            kind: stickerKind,
            at: at,
          );
      return CompletionOutcome(
        stars: r.stars,
        bestStars: row.bestStars,
        attempts: row.attempts,
        stickerId: stickerId,
        newSticker: isNew,
      );
    });
  }

  /// Card ids the child has stickers for.
  Future<Set<String>> stickers(String profileId) async => {
    for (final i in await _dao.ownedItemsOfKind(profileId, stickerKind))
      if (cardOfSticker(i.itemId) != null) cardOfSticker(i.itemId)!,
  };

  Future<int> totalStars(String profileId) async =>
      (await _dao.rewardsFor(profileId))?.totalStars ?? 0;

  /// Stars the child can still spend in the wardrobe (FR-RWD-03): the total
  /// earned minus what was spent. This is the count children see.
  Future<int> spendableStars(String profileId) async =>
      (await _dao.rewardsFor(profileId))?.spendableStars ?? 0;

  /// How many times the child finished [step] on [cardId] (0 if never).
  /// The Play step uses it to take turns between a card's games.
  Future<int> timesDone(String profileId, String cardId, StepType step) async {
    for (final r in await _dao.progressForCard(profileId, cardId)) {
      if (r.step == step.name) return r.attempts;
    }
    return 0;
  }

  /// Best stars for each step the child has completed on [cardId].
  Future<Map<StepType, int>> stepStars(String profileId, String cardId) async {
    final byName = StepType.values.asNameMap();
    return {
      for (final r in await _dao.progressForCard(profileId, cardId))
        if (byName[r.step] != null) byName[r.step]!: r.bestStars,
    };
  }

  /// The level a child last reached in [gameId] (FR-GAM-02), or null.
  Future<int?> gameLevel(String profileId, String gameId) =>
      _dao.gameLevel(profileId, gameId);

  Future<void> saveGameLevel(String profileId, String gameId, int level) =>
      _dao.setGameLevel(
        profileId,
        gameId,
        level,
        DateTime.now().toUtc().millisecondsSinceEpoch,
      );

  /// The parent's report for one child (FR-PAR-02).
  Future<ProgressReport> report(String profileId, {DateTime? now}) async {
    final at = now ?? DateTime.now();
    final steps = StepType.values.asNameMap();
    final acts = ActivityType.values.asNameMap();
    final weekAgo = DateTime(
      at.year,
      at.month,
      at.day,
    ).subtract(const Duration(days: ProgressReport.reportDays));
    final progress = await _dao.progressForProfile(profileId);
    final log = await _dao.logSince(
      profileId,
      weekAgo.toUtc().millisecondsSinceEpoch,
    );
    // The recent list can reach back past a week, so read it separately.
    final recentLog = await _dao.recentLog(profileId, 8);
    final byId = {
      for (final r in [...log, ...recentLog]) r.id: r,
    };
    return buildProgressReport(
      progress: [
        for (final p in progress)
          if (steps[p.step] != null)
            ProgressRow(
              cardId: p.cardId,
              step: steps[p.step]!,
              bestStars: p.bestStars,
              bestAccuracy: p.bestAccuracy,
            ),
      ],
      log: [
        for (final r in byId.values)
          if (acts[r.activity] != null)
            LogRow(
              activity: acts[r.activity]!,
              stars: r.stars,
              durationSec: r.durationSec,
              playedAt: DateTime.fromMillisecondsSinceEpoch(
                r.playedAt,
                isUtc: true,
              ),
              cardId: r.cardId,
              step: steps[r.step],
              gameId: r.gameId,
            ),
      ],
      totalStars: await totalStars(profileId),
      stickers: (await stickers(profileId)).length,
      now: at,
    );
  }

  /// 0-3 stars per card for the picker: the best stars across its steps.
  Future<Map<String, int>> starsByCard(String profileId) async {
    final out = <String, int>{};
    for (final r in await _dao.progressForProfile(profileId)) {
      final best = out[r.cardId] ?? 0;
      out[r.cardId] = r.bestStars > best ? r.bestStars : best;
    }
    return out;
  }

  /// Best stars per card for one [step], for the activity-first picker.
  /// Cards where the step was never finished are left out.
  Future<Map<String, int>> starsByCardForStep(
    String profileId,
    StepType step,
  ) async => {
    for (final r in await _dao.progressForProfile(profileId))
      if (r.step == step.name) r.cardId: r.bestStars,
  };
}
