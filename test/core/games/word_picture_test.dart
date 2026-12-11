import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_kids_doodle/core/games/game_data.dart';
import 'package:smart_kids_doodle/core/games/word_picture.dart';

GameData shipped() => GameData.fromJson(
  jsonDecode(
    File('assets/packs/nature/games/word_picture.json').readAsStringSync(),
  ) as Map<String, dynamic>,
);

const boards = [
  Size(320, 500),
  Size(400, 700),
  Size(900, 1100),
  Size(900, 400),
];

void main() {
  final data = shipped();
  final pairs = {
    for (final p in (data.extra['pairs'] as List).cast<Map<String, dynamic>>())
      p['word'] as String: p['picture'] as String,
  };

  test("every level shows the word's picture among distinct others, "
      'inside the board and at least 72 dp', () {
    for (final board in boards) {
      for (var level = 1; level <= data.maxLevel; level++) {
        for (var seed = 0; seed < 8; seed++) {
          final r = const WordPictureGame().buildRound(
            data,
            level,
            Random(seed),
            board,
          );
          final want = data.level(level)['choices'] as int;
          expect(r.choices, hasLength(want));
          expect(r.answer, pairs[r.word]);
          final ids = r.choices.map((c) => c.cardId).toList();
          expect(ids.toSet(), hasLength(want), reason: 'no repeats');
          expect(ids.where((id) => id == r.answer), hasLength(1));
          final box = Offset.zero & board;
          for (final c in r.choices) {
            expect(c.size, greaterThanOrEqualTo(72), reason: '$board');
            expect(box.intersect(c.rect), c.rect, reason: '$board');
            expect(c.rect.overlaps(r.wordRect), isFalse);
          }
          for (var i = 0; i < r.choices.length; i++) {
            for (var j = i + 1; j < r.choices.length; j++) {
              expect(r.choices[i].rect.overlaps(r.choices[j].rect), isFalse);
            }
          }
        }
      }
    }
  });

  test('a wrong picture fades once; the right one ends the round', () {
    final r = const WordPictureGame().buildRound(
      data,
      2,
      Random(3),
      const Size(400, 700),
    );
    final wrong = r.answerIndex == 0 ? 1 : 0;
    expect(r.tap(wrong), WordTap.wrong);
    expect(r.tried, {wrong});
    expect(r.tap(wrong), WordTap.ignored, reason: 'already tried');
    expect(r.isComplete, isFalse);
    expect(r.tap(r.answerIndex), WordTap.correct);
    expect(r.isComplete, isTrue);
    expect(r.tap(wrong == 0 ? 2 : 0), WordTap.ignored, reason: 'round over');
  });
}
