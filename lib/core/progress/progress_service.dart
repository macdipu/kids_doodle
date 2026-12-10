import 'package:smart_kids_doodle/core/db/progress_dao.dart';
import 'package:smart_kids_doodle/core/domain/profile_models.dart';

class CompletionOutcome {
  const CompletionOutcome({
    required this.stars,
    required this.bestStars,
    required this.attempts,
  });

  /// Stars earned by this attempt.
  final int stars;

  /// Best stars ever for this card and step.
  final int bestStars;
  final int attempts;

  bool get isNewBest => stars >= bestStars && attempts > 0;
}

/// Records finished activities. One transaction updates progress, the
/// activity log and reward stars (docs/ARCHITECTURE.md → completion sequence).
class ProgressService {
  ProgressService(this._dao);

  final ProgressDao _dao;

  Future<CompletionOutcome> recordResult(ActivityResult r) async {
    final row = await _dao.recordResult(
      id: r.id,
      profileId: r.profileId,
      activity: r.activity.name,
      stars: r.stars,
      durationSec: r.durationSec,
      playedAt: r.playedAt.toUtc().millisecondsSinceEpoch,
      cardId: r.cardId,
      step: r.step?.name,
      gameId: r.gameId,
      accuracy: r.accuracy,
    );
    return CompletionOutcome(
      stars: r.stars,
      bestStars: row.bestStars,
      attempts: row.attempts,
    );
  }
}
