import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:smart_kids_doodle/core/content/alphabet_filter.dart';
import 'package:smart_kids_doodle/core/content/content_providers.dart';
import 'package:smart_kids_doodle/core/domain/content_models.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/progress/age_providers.dart';
import 'package:smart_kids_doodle/core/progress/progress_providers.dart';
import 'package:smart_kids_doodle/core/progress/unlock_policy.dart';

part 'item_providers.g.dart';

/// Whether the active child sees a card: old enough for it (ADR-029) and
/// in one of the child's alphabets (FR-LOC-01, ADR-057).
@riverpod
Future<bool Function(ContentCard)> showsCard(Ref ref) async {
  final rules = ref.watch(ageRulesProvider);
  final settings = ref.watch(activeProfileProvider).value?.settings;
  final repo = await ref.watch(contentRepositoryProvider.future);
  final alphabet = AlphabetFilter.forChild(repo, settings);
  bool shows(ContentCard c) => rules.showsCard(c) && alphabet.showsCard(c);
  return shows;
}

/// Worlds that have at least one card the active child sees, in map order
/// (pictures first for 2–3; ADR-029).
@riverpod
Future<List<WorldId>> availableWorlds(Ref ref) async {
  final rules = ref.watch(ageRulesProvider);
  final shows = await ref.watch(showsCardProvider.future);
  final repo = await ref.watch(contentRepositoryProvider.future);
  return rules.orderWorlds([
    for (final w in WorldId.values)
      if (repo.cardsFor(w).any(shows)) w,
  ]);
}

/// A world's cards the active child sees (no words below 4–6, only the
/// child's alphabets).
@riverpod
Future<List<ContentCard>> worldCards(Ref ref, WorldId world) async {
  final shows = await ref.watch(showsCardProvider.future);
  final repo = await ref.watch(contentRepositoryProvider.future);
  return repo.cardsFor(world).where(shows).toList();
}

/// Every card of every world, in map order, for the activity-first picker.
/// Numbers, shapes and colours show up here once their packs exist.
@riverpod
Future<List<ContentCard>> allCards(Ref ref) async {
  final shows = await ref.watch(showsCardProvider.future);
  final repo = await ref.watch(contentRepositoryProvider.future);
  return [for (final w in WorldId.values) ...repo.cardsFor(w).where(shows)];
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
