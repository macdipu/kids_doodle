import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_kids_doodle/core/games/game_data.dart';
import 'package:smart_kids_doodle/core/games/word_picture.dart';

const board = Size(400, 700);
const game = WordPictureGame(id: 'letter_picture');

/// Letter to picture's last level shows the small letter of a capital
/// (FR-DRG-02: 2 → 3 → 4 choices → lowercase).
void main() {
  final json = jsonDecode(
    File('assets/packs/nature/games/letter_picture.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  final data = GameData.fromJson(json);
  final alias = (json['alias'] as Map).cast<String, String>();
  final lowerOf = {for (final e in alias.entries) e.value: e.key};
  final starts = <String, Set<String>>{};
  for (final p in (json['pairs'] as List).cast<Map<String, dynamic>>()) {
    (starts[p['word'] as String] ??= {}).add(p['picture'] as String);
  }

  test('the shipped file has 2, 3, 4 choices, then a lowercase level of 4', () {
    expect(data.maxLevel, 4);
    expect([for (final l in data.levels) l['choices']], [2, 3, 4, 4]);
    expect(
      [for (final l in data.levels) l['lowercase'] == true],
      [false, false, false, true],
    );
  });

  test('from B at the lowercase level: b is shown, a B picture is the '
      'answer and no other B picture is offered', () {
    for (var seed = 0; seed < 20; seed++) {
      final r = game.buildRound(
        data.forCard('latin_B'),
        4,
        Random(seed),
        board,
      );
      expect(r.word, 'latin_lower_b');
      expect(starts['latin_B'], contains(r.answer));
      expect(r.choices, hasLength(4));
      final wrong = [
        for (final c in r.choices)
          if (c.cardId != r.answer) c.cardId,
      ];
      expect(wrong.where(starts['latin_B']!.contains), isEmpty);
    }
  });

  test('every capital with pictures shows its small letter at the lowercase '
      'level and itself at level 3', () {
    for (final letter in starts.keys) {
      final r4 = game.buildRound(data.forCard(letter), 4, Random(1), board);
      expect(r4.word, lowerOf[letter], reason: letter);
      expect(starts[letter], contains(r4.answer));
      final r3 = game.buildRound(data.forCard(letter), 3, Random(1), board);
      expect(r3.word, letter);
    }
  });

  test('a small letter still shows itself at the lowercase level', () {
    final r = game.buildRound(
      data.forCard('latin_lower_d'),
      4,
      Random(2),
      board,
    );
    expect(r.word, 'latin_lower_d');
    expect(starts['latin_D'], contains(r.answer));
  });

  test('a card without pictures deals a random small letter', () {
    for (var seed = 0; seed < 10; seed++) {
      final r = game.buildRound(
        data.forCard('latin_Q'),
        4,
        Random(seed),
        board,
      );
      final capital = alias[r.word];
      expect(capital, isNotNull, reason: r.word);
      expect(starts[capital], contains(r.answer));
    }
  });

  test('without lowercase cards (no alias) the capital stays', () {
    final noAlias = GameData.fromJson({...json}..remove('alias'));
    final r = game.buildRound(noAlias.forCard('latin_B'), 4, Random(1), board);
    expect(r.word, 'latin_B');
  });
}
