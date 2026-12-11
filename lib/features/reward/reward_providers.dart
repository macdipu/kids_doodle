import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/progress/progress_providers.dart';
import 'package:smart_kids_doodle/core/progress/progress_service.dart';

part 'reward_providers.g.dart';

/// What the reward screen celebrates.
class Completion {
  const Completion({
    required this.cardId,
    required this.step,
    required this.outcome,
    this.accuracy,
  });

  final String cardId;
  final StepType step;
  final CompletionOutcome outcome;
  final double? accuracy;
}

/// Set by an activity when it has saved its result; the screen then moves to
/// `/reward`. Null until something has been completed.
@Riverpod(keepAlive: true)
class LastCompletion extends _$LastCompletion {
  @override
  Completion? build() => null;

  void set(Completion c) => state = c;
}

/// Card ids the active child has stickers for.
@riverpod
Future<Set<String>> ownedStickers(Ref ref) async {
  final profile = ref.watch(activeProfileProvider).value;
  if (profile == null) return {};
  return await ref.watch(progressServiceProvider).stickers(profile.id);
}

@riverpod
Future<int> totalStars(Ref ref) async {
  final profile = ref.watch(activeProfileProvider).value;
  if (profile == null) return 0;
  return await ref.watch(progressServiceProvider).totalStars(profile.id);
}

/// Stars the active child can spend: the count on the home map, sticker
/// book and wardrobe (FR-RWD-03). Buying in the wardrobe lowers it.
@riverpod
Future<int> spendableStars(Ref ref) async {
  final profile = ref.watch(activeProfileProvider).value;
  if (profile == null) return 0;
  return await ref.watch(progressServiceProvider).spendableStars(profile.id);
}

/// True when the active child can open today's gift on the home map
/// (FR-RWD-04). False with no child, or if it cannot be read: a child never
/// sees an error, the gift just waits.
@riverpod
Future<bool> dailyGiftReady(Ref ref) async {
  final profile = ref.watch(activeProfileProvider).value;
  if (profile == null) return false;
  try {
    return await ref.watch(progressServiceProvider).dailyGiftReady(profile.id);
  } on Object catch (e) {
    debugPrint('Daily gift check failed: $e');
    return false;
  }
}
