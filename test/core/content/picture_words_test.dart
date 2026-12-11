import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_kids_doodle/core/content/content_repository.dart';
import 'package:smart_kids_doodle/core/domain/content_models.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/widgets/card_face.dart';

import 'content_repository_test.dart' show DiskPackAssets;

/// Picture words with no drawn picture yet (ADR-056): Meet shows a speaker.
const undrawn = {'Nose'};

void main() {
  late ContentRepository repo;

  setUpAll(() async {
    repo = await ContentRepository.load(DiskPackAssets());
  });

  List<(ContentCard, PictureWord)> allWords() => [
    for (final world in WorldId.values)
      for (final card in repo.cardsFor(world))
        for (final w in repo.pictureWords(card.id)) (card, w),
  ];

  test('every picture word names a page that draws, except the undrawn', () {
    final words = allWords();
    expect(words, isNotEmpty);
    for (final (card, w) in words) {
      final reason = '${card.id}: ${w.word}';
      if (undrawn.contains(w.word)) {
        expect(w.picture, isNull, reason: reason);
        continue;
      }
      final page = repo.page(w.picture!);
      expect(page, isNotNull, reason: reason);
      expect(CardPicture.of(page!), isNotNull, reason: reason);
    }
  });

  test('a word shows the same picture on every card that has it', () {
    final byWord = <String, Set<String?>>{};
    for (final (_, w) in allWords()) {
      (byWord[w.word] ??= {}).add(w.picture);
    }
    for (final e in byWord.entries) {
      expect(e.value, hasLength(1), reason: e.key);
    }
  });

  test("a word with a picture card borrows that card's page", () {
    final a = repo.pictureWords('latin_A');
    expect(
      a.firstWhere((w) => w.word == 'Apple').picture,
      repo.card('fruits_apple')!.coloringPageId,
    );
    final b = repo.pictureWords('latin_lower_b');
    expect(b.firstWhere((w) => w.word == 'Bear').picture, 'page_animals_bear');
    expect(b.firstWhere((w) => w.word == 'Ball').picture, 'page_meet_ball');
  });

  test('animals drawn for picture words have brows, not eyes (ADR-027)', () {
    for (final name in ['ant', 'cow', 'elephant', 'goat', 'monkey', 'yak']) {
      final page = repo.page('page_meet_$name')!;
      final labels = page.regions.map((r) => r.label);
      expect(labels, isNot(contains('eye')), reason: name);
      expect(labels, isNot(contains('pupil')), reason: name);
    }
  });

  test('a picture word without "picture" still loads', () {
    final w = PictureWord.fromJson(
      jsonDecode('{"word": "Nose", "image": "i.webp", "audio": "a.m4a"}')
          as Map<String, dynamic>,
    );
    expect(w.picture, isNull);
  });
}
