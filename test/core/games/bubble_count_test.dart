import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_kids_doodle/core/games/bubble_count.dart';
import 'package:smart_kids_doodle/core/games/game_data.dart';
import 'package:smart_kids_doodle/core/games/word_picture.dart';

GameData shipped() => GameData.fromJson(
  jsonDecode(
    File('assets/packs/script_latin/games/bubble_count.json')
        .readAsStringSync(),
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
  const game = BubbleCountGame();
  final numbers = (data.extra['numbers'] as List).cast<String>();

  test('every level: a count in range, bubbles that do not overlap and fit '
      'above the numbers, and the answer among distinct choices', () {
    for (var level = 1; level <= data.maxLevel; level++) {
      final spec = data.level(level);
      for (final board in boards) {
        for (var seed = 0; seed < 30; seed++) {
          final r = game.buildRound(data, level, Random(seed), board);
          final n = r.bubbles.length;
          expect(n, inInclusiveRange(spec['min'] as int, spec['max'] as int));
          expect(r.answer, numbers[n]);
          expect(r.size, greaterThanOrEqualTo(64));
          final choiceTop = r.choices.map((c) => c.rect.top).reduce(min);
          for (var i = 0; i < n; i++) {
            final a = r.bubbleRect(i);
            expect(a.left, greaterThanOrEqualTo(-0.01));
            expect(a.right, lessThanOrEqualTo(board.width + 0.01));
            expect(a.top, greaterThanOrEqualTo(-0.01));
            expect(a.bottom, lessThanOrEqualTo(choiceTop));
            for (var j = i + 1; j < n; j++) {
              expect(
                (r.bubbles[i] - r.bubbles[j]).distance,
                greaterThanOrEqualTo(r.size - 0.01),
              );
            }
          }
          final ids = [for (final c in r.choices) c.cardId];
          expect(ids, hasLength(spec['choices']));
          expect(ids.toSet(), hasLength(ids.length));
          expect(ids, contains(r.answer));
          expect(ids, isNot(contains('latin_0')));
          for (final c in r.choices) {
            expect(c.size, greaterThanOrEqualTo(64));
            expect(c.rect.bottom, lessThanOrEqualTo(board.height + 0.01));
          }
        }
      }
    }
  });

  test('played from 7, there are 7 bubbles; from 0 or 15, a count in '
      'range', () {
    final seven = game.buildRound(
      data.forCard('latin_7'),
      1,
      Random(1),
      const Size(400, 700),
    );
    expect(seven.bubbles, hasLength(7));
    expect(seven.answer, 'latin_7');
    for (final card in ['latin_0', 'latin_15']) {
      final r = game.buildRound(
        data.forCard(card),
        1,
        Random(2),
        const Size(400, 700),
      );
      expect(r.bubbles.length, inInclusiveRange(1, 3));
    }
  });

  test('numbers wait until every bubble has popped; then a wrong one fades '
      'once and the right one ends the round', () {
    final r = game.buildRound(data, 2, Random(4), const Size(400, 700));
    final wrong = r.answerIndex == 0 ? 1 : 0;
    expect(r.tapChoice(r.answerIndex), WordTap.ignored);
    for (var i = 0; i < r.bubbles.length; i++) {
      expect(r.counted, isFalse);
      expect(r.tapBubble(i), BubbleTap.popped);
      expect(r.countCard, numbers[i + 1]);
      expect(r.tapBubble(i), BubbleTap.ignored);
    }
    expect(r.counted, isTrue);
    expect(r.tapChoice(wrong), WordTap.wrong);
    expect(r.tapChoice(wrong), WordTap.ignored);
    expect(r.tapChoice(r.answerIndex), WordTap.correct);
    expect(r.isComplete, isTrue);
  });
}
