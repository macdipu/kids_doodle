import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_kids_doodle/core/games/game_data.dart';
import 'package:smart_kids_doodle/core/games/odd_one_out.dart';
import 'package:smart_kids_doodle/core/games/word_picture.dart';

GameData shipped() => GameData.fromJson(
  jsonDecode(
    File('assets/packs/nature/games/odd_one_out.json').readAsStringSync(),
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
  final groups = {
    for (final e in (data.extra['groups'] as Map).entries)
      e.key as String: (e.value as List).cast<String>(),
  };
  String groupOf(String id) =>
      groups.entries.firstWhere((e) => e.value.contains(id)).key;

  test('every level: one picture from another group, the rest from one '
      'group, all different and on the board', () {
    const game = OddOneOutGame();
    for (var level = 1; level <= data.maxLevel; level++) {
      for (final board in boards) {
        for (var seed = 0; seed < 30; seed++) {
          final r = game.buildRound(data, level, Random(seed), board);
          final ids = [for (final c in r.choices) c.cardId];
          expect(ids.toSet(), hasLength(ids.length));
          expect(ids, hasLength(data.level(level)['choices']));
          expect(r.prompt, OddOneOutGame.question);
          expect(ids.where((id) => id == r.answer), hasLength(1));
          final rest = ids.where((id) => id != r.answer).map(groupOf).toSet();
          expect(rest, hasLength(1));
          expect(groupOf(r.answer), isNot(rest.single));
          final area = Offset.zero & board;
          for (final c in r.choices) {
            expect(area.contains(c.rect.topLeft), isTrue);
            expect(c.rect.right, lessThanOrEqualTo(board.width + 0.01));
            expect(c.rect.bottom, lessThanOrEqualTo(board.height + 0.01));
            expect(c.size, greaterThanOrEqualTo(64));
          }
        }
      }
    }
  });

  test('level 3 takes the odd picture from a group easy to mix up', () {
    const game = OddOneOutGame();
    const near = {
      'fruits': 'vegetables',
      'vegetables': 'fruits',
      'animals': 'birds',
      'birds': 'animals',
    };
    for (var seed = 0; seed < 40; seed++) {
      final r = game.buildRound(
        data.forCard('fruits_apple'),
        3,
        Random(seed),
        const Size(400, 700),
      );
      expect(groupOf(r.answer), near['fruits']);
    }
    // A group with no near one (vehicles) takes any other group.
    final r = game.buildRound(
      data.forCard('vehicles_car'),
      3,
      Random(1),
      const Size(400, 700),
    );
    expect(groupOf(r.answer), isNot('vehicles'));
  });

  test('played from a picture card, the card is among those that belong', () {
    const game = OddOneOutGame();
    for (var seed = 0; seed < 20; seed++) {
      final r = game.buildRound(
        data.forCard('animals_dog'),
        1,
        Random(seed),
        const Size(400, 700),
      );
      final ids = [for (final c in r.choices) c.cardId];
      expect(ids, contains('animals_dog'));
      expect(r.answer, isNot('animals_dog'));
      expect(groupOf(r.answer), isNot('animals'));
    }
  });

  test('a picture that belongs fades; the odd one ends the round', () {
    final r = const OddOneOutGame().buildRound(
      data,
      2,
      Random(3),
      const Size(400, 700),
    );
    final wrong = r.choices.indexWhere((c) => c.cardId != r.answer);
    expect(r.tap(wrong), WordTap.wrong);
    expect(r.tap(wrong), WordTap.ignored);
    expect(r.tap(r.answerIndex), WordTap.correct);
    expect(r.isComplete, isTrue);
  });
}
