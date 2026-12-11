import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_kids_doodle/core/games/game_data.dart';
import 'package:smart_kids_doodle/core/games/missing_letter.dart';

GameData shipped() => GameData.fromJson(
  jsonDecode(
    File('assets/packs/script_latin/games/missing_letter.json')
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
  test('missing number: played from 12, 12 is the gap in a run of 0–20', () {
    final numbers = GameData.fromJson(
      jsonDecode(
        File('assets/packs/script_latin/games/missing_number.json')
            .readAsStringSync(),
      ) as Map<String, dynamic>,
    );
    const game = MissingLetterGame(id: 'missing_number');
    for (var seed = 0; seed < 20; seed++) {
      final r = game.buildRound(
        numbers.forCard('latin_12'),
        3,
        Random(seed),
        const Size(400, 700),
      );
      expect(r.answer, 'latin_12');
      expect(r.sequence, hasLength(4));
      expect(r.choices.map((c) => c.cardId), contains('latin_12'));
    }
  });

  final data = shipped();
  final sequences = [
    for (final s in (data.extra['sequences'] as Map).values)
      (s as List).cast<String>(),
  ];

  test('every level: a run in order with one gap; the gap is the answer and '
      'is among distinct choices that are not in the run', () {
    const game = MissingLetterGame();
    for (var level = 1; level <= data.maxLevel; level++) {
      final spec = data.level(level);
      for (final board in boards) {
        for (var seed = 0; seed < 30; seed++) {
          final r = game.buildRound(data, level, Random(seed), board);
          final run = r.sequence!;
          expect(run, hasLength(spec['shown']));
          expect(run.where((c) => c == null), hasLength(1));
          final full = [for (final c in run) c ?? r.answer];
          final sequence = sequences.firstWhere((s) => s.contains(r.answer));
          final start = sequence.indexOf(full.first);
          expect(full, sequence.sublist(start, start + full.length));

          final ids = [for (final c in r.choices) c.cardId];
          expect(ids, hasLength(spec['choices']));
          expect(ids.toSet(), hasLength(ids.length));
          expect(ids.where((id) => id == r.answer), hasLength(1));
          for (final id in ids) {
            if (id != r.answer) expect(full, isNot(contains(id)));
            expect(sequence, contains(id));
          }
          for (final c in r.choices) {
            expect(c.rect.left, greaterThanOrEqualTo(-0.01));
            expect(c.rect.right, lessThanOrEqualTo(board.width + 0.01));
            expect(c.rect.bottom, lessThanOrEqualTo(board.height + 0.01));
            expect(c.size, greaterThanOrEqualTo(64));
          }
        }
      }
    }
  });

  test('played from a letter, that letter is the gap; A and Z stay inside '
      'the alphabet', () {
    const game = MissingLetterGame();
    for (final letter in [
      'latin_A',
      'latin_M',
      'latin_Z',
      'latin_lower_a',
      'latin_lower_m',
      'latin_lower_z',
    ]) {
      for (var seed = 0; seed < 20; seed++) {
        final r = game.buildRound(
          data.forCard(letter),
          3,
          Random(seed),
          const Size(400, 700),
        );
        expect(r.answer, letter);
        final full = [for (final c in r.sequence!) c ?? r.answer];
        if (letter.endsWith('A') || letter.endsWith('_a')) {
          expect(full.first, letter);
        }
        if (letter.endsWith('Z') || letter.endsWith('_z')) {
          expect(full.last, letter);
        }
        // Small letters only with small letters, capitals with capitals.
        final lower = letter.contains('lower');
        for (final c in [...full, ...r.choices.map((c) => c.cardId)]) {
          expect(c.contains('lower'), lower);
        }
      }
    }
  });
}
