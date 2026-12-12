import 'package:flutter_test/flutter_test.dart';
import 'package:smart_kids_doodle/core/domain/content_models.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/progress/age_rules.dart';

ContentCard card(String id, CardType type) => ContentCard(
  id: id,
  type: type,
  world: WorldId.abcForest,
  order: 1,
  display: id,
  names: const {},
);

void main() {
  const toddler = AgeRules(AgeBand.toddler);
  const preK = AgeRules(AgeBand.preK);
  const kinder = AgeRules(AgeBand.kinder);
  final word = card('words_cat', CardType.word);
  final letter = card('latin_A', CardType.letterUpper);

  test('words and free trace are for 4–6 only', () {
    for (final r in [toddler, preK]) {
      expect(r.showsCard(word), isFalse, reason: '${r.band}');
      expect(r.showsCard(letter), isTrue);
      expect(r.allowsStep(StepType.freeTrace), isFalse);
      expect(r.allowsStep(StepType.dotTrace), isTrue);
    }
    expect(kinder.showsCard(word), isTrue);
    expect(kinder.allowsStep(StepType.freeTrace), isTrue);
  });

  test('pictures lead for 2–3; the map order stays for older children', () {
    const worlds = [WorldId.abcForest, WorldId.natureGarden];
    expect(toddler.orderWorlds(worlds), [
      WorldId.natureGarden,
      WorldId.abcForest,
    ]);
    expect(preK.orderWorlds(worlds), worlds);
    expect(kinder.orderWorlds(worlds), worlds);
  });

  test('toddlers get bigger, livelier screens; 4–6 calmer ones', () {
    expect(toddler.uiScale, greaterThan(preK.uiScale));
    expect(preK.uiScale, 1);
    expect(kinder.uiScale, 1);
    expect(toddler.motion, greaterThan(preK.motion));
    expect(kinder.motion, lessThan(preK.motion));
    expect(toddler.idlePrompts, isTrue);
    expect(preK.idlePrompts, isFalse);
    expect(toddler.gameDemoEveryRound, isTrue);
    expect(preK.gameDemoEveryRound, isFalse);
    expect(kinder.gameDemoEveryRound, isFalse);
  });

  test('coloring offers fewer choices to 2–3 only', () {
    expect(toddler.simpleColoring, isTrue);
    expect(toddler.coloringColors, 8);
    for (final r in [preK, kinder]) {
      expect(r.simpleColoring, isFalse);
      expect(r.coloringColors, 12);
    }
  });

  test('no child plays at 3–4', () {
    expect(AgeRules.of(null).band, AgeBand.preK);
  });
}
