import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:smart_kids_doodle/core/db/unique_id.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/domain/profile_models.dart';
import 'package:smart_kids_doodle/core/progress/progress_providers.dart';
import 'package:smart_kids_doodle/features/item_picker/item_providers.dart';
import 'package:smart_kids_doodle/features/reward/reward_providers.dart';

/// Saves a finished activity for the active child and publishes it so the
/// screen can move on to the reward (docs/ARCHITECTURE.md → completion
/// sequence). Retries once on failure; a child never sees a save error.
Future<void> saveCompletion(
  Ref ref, {
  required String cardId,
  required StepType step,
  required ActivityType activity,
  required int stars,
  required int durationSec,
  double? accuracy,
  String? gameId,
}) async {
  final profile = ref.read(activeProfileProvider).value;
  if (profile == null) return;
  final now = DateTime.now().toUtc();
  final result = ActivityResult(
    id: uniqueId('r', now),
    profileId: profile.id,
    cardId: cardId,
    step: step,
    activity: activity,
    stars: stars,
    accuracy: accuracy,
    gameId: gameId,
    durationSec: durationSec,
    playedAt: now,
  );
  for (var attempt = 0; attempt < 2; attempt++) {
    try {
      final outcome = await ref
          .read(progressServiceProvider)
          .recordResult(result);
      // The child may have left the screen while the write was in flight.
      if (!ref.mounted) return;
      ref
        ..invalidate(itemHubProvider(cardId))
        ..invalidate(cardStarsProvider)
        ..invalidate(stepCardStarsProvider)
        ..invalidate(ownedStickersProvider)
        ..invalidate(totalStarsProvider)
        ..invalidate(spendableStarsProvider);
      ref
          .read(lastCompletionProvider.notifier)
          .set(
            Completion(
              cardId: cardId,
              step: step,
              outcome: outcome,
              accuracy: accuracy,
            ),
          );
      return;
    } on Object catch (e) {
      debugPrint('Saving $step failed (attempt ${attempt + 1}): $e');
    }
  }
}
