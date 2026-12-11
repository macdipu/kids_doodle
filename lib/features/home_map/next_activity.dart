import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:smart_kids_doodle/core/domain/content_models.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/progress/age_providers.dart';
import 'package:smart_kids_doodle/core/progress/age_rules.dart';
import 'package:smart_kids_doodle/core/progress/progress_providers.dart';
import 'package:smart_kids_doodle/features/item_hub/item_hub_screen.dart';
import 'package:smart_kids_doodle/features/item_picker/item_providers.dart';

part 'next_activity.g.dart';

/// The activity the home map's footprint trail leads to (FR-HOME-02).
class NextActivity {
  const NextActivity({
    required this.card,
    required this.step,
    required this.route,
  });

  final ContentCard card;
  final StepType step;

  /// Where the trail's go button opens the step (see `stepRoute`).
  final String route;

  WorldId get world => card.world;
}

/// The first unfinished step of the lowest-order card (FR-HOME-02, ADR-046).
///
/// [cards] must be in map order: worlds as the home map shows them (pictures
/// first for 2–3, ADR-029), then each world's cards by `order`. [done] maps
/// a card id to the steps the child has finished on it.
///
/// Only cards the child sees and steps the card has for this child count
/// (`availableSteps`: no tracing on picture cards, no free trace below 4–6,
/// no Play without a game). The first unfinished step of a card is always
/// open in the hub, since every step before it is done (FR-HOME-04), so
/// "unlock all" changes nothing. Null when every step is done.
NextActivity? suggestNextActivity({
  required List<ContentCard> cards,
  required Map<String, Set<StepType>> done,
  required AgeRules rules,
}) {
  for (final card in cards) {
    if (!rules.showsCard(card)) continue;
    final finished = done[card.id] ?? const <StepType>{};
    for (final step in StepType.values) {
      if (finished.contains(step)) continue;
      final route = stepRoute(card, step, rules: rules);
      if (route == null) continue;
      return NextActivity(card: card, step: step, route: route);
    }
  }
  return null;
}

/// The active child's next activity, or null (no child, nothing left).
/// Reloads whenever a step is recorded, since both `saveCompletion` and
/// `recordStepDone` invalidate [stepCardStarsProvider].
@riverpod
Future<NextActivity?> nextActivity(Ref ref) async {
  final profile = ref.watch(activeProfileProvider).value;
  if (profile == null) return null;
  final rules = ref.watch(ageRulesProvider);
  final worlds = await ref.watch(availableWorldsProvider.future);
  final cards = <ContentCard>[
    for (final w in worlds) ...await ref.watch(worldCardsProvider(w).future),
  ];
  final done = <String, Set<StepType>>{};
  for (final step in StepType.values) {
    final stars = await ref.watch(stepCardStarsProvider(step).future);
    for (final id in stars.keys) {
      (done[id] ??= <StepType>{}).add(step);
    }
  }
  return suggestNextActivity(cards: cards, done: done, rules: rules);
}
