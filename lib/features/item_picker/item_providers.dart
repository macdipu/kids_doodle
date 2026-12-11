import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:smart_kids_doodle/core/content/content_providers.dart';
import 'package:smart_kids_doodle/core/domain/content_models.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/progress/progress_providers.dart';
import 'package:smart_kids_doodle/core/progress/unlock_policy.dart';

part 'item_providers.g.dart';

/// Worlds that have at least one card, in map order.
@riverpod
Future<List<WorldId>> availableWorlds(Ref ref) async {
  final repo = await ref.watch(contentRepositoryProvider.future);
  return [
    for (final w in WorldId.values)
      if (repo.cardsFor(w).isNotEmpty) w,
  ];
}

@riverpod
Future<List<ContentCard>> worldCards(Ref ref, WorldId world) async {
  final repo = await ref.watch(contentRepositoryProvider.future);
  return repo.cardsFor(world);
}

/// Every card of every world, in map order, for the activity-first picker.
/// Numbers, shapes and colours show up here once their packs exist.
@riverpod
Future<List<ContentCard>> allCards(Ref ref) async {
  final repo = await ref.watch(contentRepositoryProvider.future);
  return [for (final w in WorldId.values) ...repo.cardsFor(w)];
}

/// 0-3 stars per card for one step, for the active child.
@riverpod
Future<Map<String, int>> stepCardStars(Ref ref, StepType step) async {
  final profile = ref.watch(activeProfileProvider).value;
  if (profile == null) return {};
  return await ref
      .watch(progressServiceProvider)
      .starsByCardForStep(profile.id, step);
}

/// 0-3 stars per card for the active child.
@riverpod
Future<Map<String, int>> cardStars(Ref ref) async {
  final profile = ref.watch(activeProfileProvider).value;
  if (profile == null) return {};
  return await ref.watch(progressServiceProvider).starsByCard(profile.id);
}

class ItemHubData {
  const ItemHubData({
    required this.card,
    required this.stepStars,
    required this.unlockAll,
  });

  final ContentCard card;

  /// Best stars per completed step.
  final Map<StepType, int> stepStars;
  final bool unlockAll;

  Set<StepType> get completed => stepStars.keys.toSet();

  /// [available]: the steps this card has (see `stepRoute`).
  bool isUnlocked(StepType step, Set<StepType> available) =>
      const UnlockPolicy().isUnlocked(
        step,
        completed,
        unlockAll: unlockAll,
        available: available,
      );
}

@riverpod
Future<ItemHubData?> itemHub(Ref ref, String cardId) async {
  final repo = await ref.watch(contentRepositoryProvider.future);
  final card = repo.card(cardId);
  final profile = ref.watch(activeProfileProvider).value;
  if (card == null || profile == null) return null;
  final stars = await ref
      .watch(progressServiceProvider)
      .stepStars(profile.id, cardId);
  return ItemHubData(
    card: card,
    stepStars: stars,
    unlockAll: profile.settings.unlockAll,
  );
}
