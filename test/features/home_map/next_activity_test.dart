import 'package:flutter_test/flutter_test.dart';
import 'package:smart_kids_doodle/core/content/content_repository.dart';
import 'package:smart_kids_doodle/core/domain/content_models.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/progress/age_rules.dart';
import 'package:smart_kids_doodle/features/home_map/next_activity.dart';
import 'package:smart_kids_doodle/features/item_hub/item_hub_screen.dart';

import '../../core/content/content_repository_test.dart' show DiskPackAssets;

void main() {
  late ContentRepository repo;

  setUpAll(() async {
    repo = await ContentRepository.load(DiskPackAssets());
  });

  /// The shipped cards in map order for [rules], as `nextActivityProvider`
  /// builds them.
  List<ContentCard> mapCards(AgeRules rules) => [
    for (final w in rules.orderWorlds(WorldId.values))
      ...repo.cardsFor(w).where(rules.showsCard),
  ];

  /// Every step [card] has for [rules], marked done.
  Set<StepType> all(ContentCard card, AgeRules rules) =>
      availableSteps(card, rules: rules);

  const kinder = AgeRules(AgeBand.kinder);
  const preK = AgeRules(AgeBand.preK);
  const toddler = AgeRules(AgeBand.toddler);

  test('fresh child: meet the first letter', () {
    final next = suggestNextActivity(
      cards: mapCards(kinder),
      done: const {},
      rules: kinder,
    )!;
    expect(next.card.id, 'latin_A');
    expect(next.step, StepType.meet);
    expect(next.world, WorldId.abcForest);
    expect(next.route, '/card/latin_A/meet');
  });

  test('progress moves to the first unfinished step, then the next card', () {
    final cards = mapCards(kinder);
    NextActivity? pick(Map<String, Set<StepType>> done) =>
        suggestNextActivity(cards: cards, done: done, rules: kinder);

    expect(
      pick({
        'latin_A': {StepType.meet},
      })!.step,
      StepType.watch,
    );
    expect(
      pick({
        'latin_A': {StepType.meet, StepType.watch},
      })!.route,
      '/card/latin_A/trace?mode=dotGuide',
    );
    // A gap counts: a step done out of order (unlock all) does not hide the
    // earlier one.
    expect(
      pick({
        'latin_A': {StepType.watch, StepType.dotTrace},
      })!.step,
      StepType.meet,
    );
    final a = repo.card('latin_A')!;
    final b = pick({'latin_A': all(a, kinder)})!;
    expect(b.card.id, 'latin_B');
    expect(b.step, StepType.meet);
  });

  test('3–4 skips free trace (ADR-029)', () {
    final next = suggestNextActivity(
      cards: mapCards(preK),
      done: {
        'latin_A': {StepType.meet, StepType.watch, StepType.dotTrace},
      },
      rules: preK,
    )!;
    expect(next.card.id, 'latin_A');
    expect(next.step, isNot(StepType.freeTrace));
    expect(next.step, isIn([StepType.color, StepType.play]));
  });

  test('2–3 starts with pictures, which have no tracing steps', () {
    final cards = mapCards(toddler);
    final first = suggestNextActivity(
      cards: cards,
      done: const {},
      rules: toddler,
    )!;
    expect(first.world, WorldId.natureGarden);
    expect(first.card.canTrace, isFalse);
    expect(first.step, StepType.meet);

    final next = suggestNextActivity(
      cards: cards,
      done: {
        first.card.id: {StepType.meet},
      },
      rules: toddler,
    )!;
    expect(next.card.id, first.card.id);
    expect(strokeSteps, isNot(contains(next.step)));
  });

  test('picture cards come after the letters for older children', () {
    final cards = mapCards(kinder);
    final done = {
      for (final c in cards)
        if (c.world != WorldId.natureGarden) c.id: all(c, kinder),
    };
    final next = suggestNextActivity(cards: cards, done: done, rules: kinder)!;
    expect(next.world, WorldId.natureGarden);
    expect(next.card.canTrace, isFalse);
    expect(next.step, StepType.meet);
  });

  test('colour cards skip the tracing steps; shapes keep them', () {
    final colours = repo.cardsFor(WorldId.colorLake);
    expect(colours, isNotEmpty);
    expect(colours.first.canTrace, isFalse);
    final afterMeet = suggestNextActivity(
      cards: colours,
      done: {
        colours.first.id: {StepType.meet},
      },
      rules: kinder,
    )!;
    expect(afterMeet.card.id, colours.first.id);
    expect(strokeSteps, isNot(contains(afterMeet.step)));

    final shapes = repo.cardsFor(WorldId.shapeMountain);
    expect(
      suggestNextActivity(
        cards: shapes,
        done: {
          shapes.first.id: {StepType.meet},
        },
        rules: kinder,
      )!.step,
      StepType.watch,
    );
  });

  test('words only for 4–6', () {
    final words = [
      for (final w in WorldId.values)
        ...repo.cardsFor(w).where((c) => c.isWord),
    ];
    expect(words, isNotEmpty);
    // A 3–4 child given only word cards has nothing to do.
    expect(
      suggestNextActivity(cards: words, done: const {}, rules: preK),
      isNull,
    );
    expect(
      suggestNextActivity(cards: words, done: const {}, rules: kinder),
      isNotNull,
    );
  });

  test('nothing left: no suggestion', () {
    for (final rules in [toddler, preK, kinder]) {
      final cards = mapCards(rules);
      final done = {for (final c in cards) c.id: all(c, rules)};
      expect(
        suggestNextActivity(cards: cards, done: done, rules: rules),
        isNull,
      );
    }
  });
}
