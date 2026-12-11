import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_kids_doodle/core/games/game_data.dart';
import 'package:smart_kids_doodle/core/games/game_registry.dart';
import 'package:smart_kids_doodle/core/games/sound_safari.dart';
import 'package:smart_kids_doodle/core/games/word_picture.dart';

GameData shipped() => GameData.fromJson(
  jsonDecode(
    File('assets/packs/nature/games/sound_safari.json').readAsStringSync(),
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
  final pairs = (data.extra['pairs'] as List).cast<Map<String, dynamic>>();
  String letterOf(String picture) =>
      pairs.firstWhere((p) => p['picture'] == picture)['letter'] as String;
  String groupOf(String picture) =>
      pairs.firstWhere((p) => p['picture'] == picture)['group'] as String;
  const game = SoundSafariGame();

  test('is registered', () {
    expect(GameRegistry.of('sound_safari'), isA<SoundSafariGame>());
  });

  test('shipped pairs: animals and birds whose name starts with the '
      'letter', () {
    for (final p in pairs) {
      final picture = p['picture'] as String;
      final name = picture.substring(picture.indexOf('_') + 1);
      expect(p['letter'], 'latin_${name[0].toUpperCase()}', reason: picture);
      expect(['animals', 'birds'], contains(p['group']));
      expect(picture, startsWith('${p['group']}_'));
    }
  });

  test('every level: one picture starts with the letter heard, the others '
      'with other letters, all from the level groups and on the board', () {
    for (var level = 1; level <= data.maxLevel; level++) {
      final groups = (data.level(level)['groups'] as List).cast<String>();
      for (final board in boards) {
        for (var seed = 0; seed < 30; seed++) {
          final r = game.buildRound(data, level, Random(seed), board);
          final ids = [for (final c in r.choices) c.cardId];
          expect(ids.toSet(), hasLength(ids.length));
          expect(ids, hasLength(data.level(level)['choices']));
          expect(r.sound, isNotNull);
          expect(r.prompt, isNull);
          expect(r.sequence, isNull);
          expect(letterOf(r.answer), r.sound);
          expect(r.word, r.answer);
          for (final id in ids) {
            expect(groups, contains(groupOf(id)));
            if (id != r.answer) expect(letterOf(id), isNot(r.sound));
          }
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

  test('levels 1 and 2 are animals only; level 3 adds birds', () {
    expect(data.level(1)['groups'], ['animals']);
    expect(data.level(2)['groups'], ['animals']);
    expect(data.level(3)['groups'], ['animals', 'birds']);
    expect([for (var l = 1; l <= 3; l++) data.level(l)['choices']], [2, 3, 4]);
  });

  test('played from a letter, every round asks for that letter', () {
    for (final letter in ['latin_B', 'latin_P', 'latin_F']) {
      for (var level = 1; level <= data.maxLevel; level++) {
        for (var seed = 0; seed < 20; seed++) {
          final r = game.buildRound(
            data.forCard(letter),
            level,
            Random(seed),
            const Size(400, 700),
          );
          expect(r.sound, letter);
          expect(letterOf(r.answer), letter);
        }
      }
    }
  });

  test('a letter with only birds brings its bird in at the animal '
      'levels', () {
    for (var seed = 0; seed < 10; seed++) {
      final r = game.buildRound(
        data.forCard('latin_O'),
        1,
        Random(seed),
        const Size(400, 700),
      );
      expect(r.answer, 'birds_owl');
      final others = r.choices.where((c) => c.cardId != r.answer);
      for (final c in others) {
        expect(groupOf(c.cardId), 'animals');
      }
    }
  });

  test('a small letter plays its capital pictures and is heard itself', () {
    final r = game.buildRound(
      data.forCard('latin_lower_b'),
      2,
      Random(1),
      const Size(400, 700),
    );
    expect(r.sound, 'latin_lower_b');
    expect(r.answer, 'animals_bear');
  });

  test('a card without pairs deals a random letter', () {
    final r = game.buildRound(
      data.forCard('latin_Q'),
      2,
      Random(4),
      const Size(400, 700),
    );
    expect(r.sound, isNot('latin_Q'));
    expect(letterOf(r.answer), r.sound);
  });

  test('a wrong picture fades; the right one ends the round', () {
    final r = game.buildRound(data, 3, Random(3), const Size(400, 700));
    final wrong = r.choices.indexWhere((c) => c.cardId != r.answer);
    expect(r.tap(wrong), WordTap.wrong);
    expect(r.tap(wrong), WordTap.ignored);
    expect(r.tap(r.answerIndex), WordTap.correct);
    expect(r.isComplete, isTrue);
  });
}
