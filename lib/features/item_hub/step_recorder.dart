import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_kids_doodle/core/db/unique_id.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/domain/profile_models.dart';
import 'package:smart_kids_doodle/core/progress/progress_providers.dart';
import 'package:smart_kids_doodle/features/item_picker/item_providers.dart';
import 'package:smart_kids_doodle/features/reward/reward_providers.dart';

/// Records a finished Meet or Watch step (1 star, FR-RWD-01; shown as a
/// tick, ADR-072). Failures are
/// logged and swallowed; a child never sees a save error.
Future<void> recordStepDone(
  WidgetRef ref, {
  required String cardId,
  required StepType step,
  required ActivityType activity,
  required int durationSec,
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
    stars: 1,
    durationSec: durationSec,
    playedAt: now,
  );
  try {
    await ref.read(progressServiceProvider).recordResult(result);
    // Hub lock state and picker stars depend on this row.
    ref
      ..invalidate(itemHubProvider(cardId))
      ..invalidate(cardStarsProvider)
      ..invalidate(stepCardStarsProvider)
      ..invalidate(totalStarsProvider)
      ..invalidate(spendableStarsProvider);
  } on Object catch (e) {
    debugPrint('Recording $step failed (ignored): $e');
  }
}
