import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:smart_kids_doodle/core/content/alphabet_filter.dart';
import 'package:smart_kids_doodle/core/content/content_providers.dart';
import 'package:smart_kids_doodle/core/domain/content_models.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/progress/age_providers.dart';
import 'package:smart_kids_doodle/core/progress/progress_providers.dart';
import 'package:smart_kids_doodle/features/item_hub/item_hub_screen.dart';

part 'activity_journey.g.dart';

/// The activity a child is working through card by card (A, then B, ...),
/// set when a card is picked in the activity-first picker and cleared when
/// a card is picked from a world's letter map. Null means the letter-first
/// journey: steps return to the card's hub.
@Riverpod(keepAlive: true)
class ActivityJourney extends _$ActivityJourney {
  @override
  StepType? build() => null;

  void start(StepType step) => state = step;

  void clear() => state = null;
}

/// Where to go once [step] on [cardId] is finished. In the activity-first
/// journey for [step] that is the same activity on the next card of the
/// same group (letters, animals…) that has it, or the activity's picker on
/// that group after the last card. Otherwise the card's hub.
String afterStepRoute(WidgetRef ref, String cardId, StepType step) {
  if (ref.read(activityJourneyProvider) != step) return '/card/$cardId';
  final rules = ref.read(ageRulesProvider);
  final repo = ref.read(contentRepositoryProvider).value;
  final current = repo?.card(cardId);
  if (repo == null || current == null) return '/activities/${step.name}';
  final alphabet = AlphabetFilter.forChild(
    repo,
    ref.read(activeProfileProvider).value?.settings,
  );
  final cards = [
    for (final w in WorldId.values)
      for (final c in repo.cardsFor(w))
        if (rules.showsCard(c) &&
            alphabet.showsCard(c) &&
            c.group == current.group &&
            stepRoute(c, step, rules: rules) != null)
          c,
  ];
  final i = cards.indexWhere((c) => c.id == cardId);
  if (i < 0 || i + 1 >= cards.length) {
    return '/activities/${step.name}?group=${current.group}';
  }
  return stepRoute(cards[i + 1], step)!;
}
