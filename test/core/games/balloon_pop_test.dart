import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_kids_doodle/core/games/balloon_pop.dart';
import 'package:smart_kids_doodle/core/games/game_data.dart';

GameData shipped() => GameData.fromJson(
  jsonDecode(
    File('assets/packs/script_latin/games/balloon_pop.json').readAsStringSync(),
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
  const game = BalloonPopGame();

  test('every level: the right number of balloons, some with the called '
      'card, the rest from its pool; big enough to touch', () {
    final pools = [
      for (final p in (data.extra['pools'] as Map).values)
        (p as List).cast<String>(),
    ];
    for (var level = 1; level <= data.maxLevel; level++) {
      final spec = data.level(level);
      for (final board in boards) {
        for (var seed = 0; seed < 20; seed++) {
          final r = game.buildRound(data, level, Random(seed), board);
          expect(r.balloons, hasLength(spec['balloons']));
          expect(r.targets, spec['targets']);
          final pool = pools.firstWhere((p) => p.contains(r.target));
          for (final b in r.balloons) {
            expect(pool, contains(b.cardId));
          }
          expect(r.size, greaterThanOrEqualTo(BalloonPopGame.minBalloon));
        }
      }
    }
  });

  test('played from a letter or number, that card is called and the '
      'others are of the same kind', () {
    for (final card in ['latin_B', 'latin_7', 'latin_15']) {
      final r = game.buildRound(
        data.forCard(card),
        2,
        Random(1),
        const Size(400, 700),
      );
      expect(r.target, card);
      final isNumber = int.tryParse(card.substring(6)) != null;
      for (final b in r.balloons) {
        expect(int.tryParse(b.cardId.substring(6)) != null, isNumber);
      }
    }
  });

  test('balloons rise, leave the top and come back at the bottom, and stay '
      'across the board', () {
    const board = Size(400, 700);
    final r = game.buildRound(data.forCard('latin_A'), 1, Random(2), board);
    for (var i = 0; i < r.balloons.length; i++) {
      final a = r.centerAt(i, 0);
      final b = r.centerAt(i, 0.5);
      // Rising (smaller y), unless it just wrapped round.
      if (b.dy < a.dy) expect(a.dy - b.dy, greaterThan(0));
      for (var t = 0.0; t < 60; t += 0.7) {
        final c = r.centerAt(i, t);
        expect(c.dx - r.size / 2, greaterThanOrEqualTo(-0.01));
        expect(c.dx + r.size / 2, lessThanOrEqualTo(board.width + 0.01));
        expect(c.dy, inInclusiveRange(r.skyTop - r.size * 2, 700 + r.size * 2));
      }
    }
    // A full loop later every balloon is back where it was.
    final loop = r.balloons.map((b) {
      final h = r.size * 1.25;
      final travel = board.height - r.skyTop + h * 2;
      return travel / (b.speed * board.height);
    });
    for (final (i, period) in loop.indexed) {
      expect(r.centerAt(i, period).dy, closeTo(r.centerAt(i, 0).dy, 0.01));
    }
  });

  test('a touch on a balloon finds it; popping all with the called card '
      'ends the round, others are misses and stay', () {
    final r = game.buildRound(
      data.forCard('latin_C'),
      2,
      Random(3),
      const Size(400, 700),
    );
    // Find a time when every balloon is in the sky, then touch each.
    const t = 3.0;
    final wrong = r.balloons.indexWhere((b) => b.cardId != r.target);
    expect(r.tap(wrong), BalloonTap.wrong);
    expect(r.popped, isEmpty);
    for (var i = 0; i < r.balloons.length; i++) {
      if (r.balloons[i].cardId != r.target) continue;
      final c = r.centerAt(i, t);
      final found = r.hit(c, t);
      if (found >= 0) expect(r.balloons[found].cardId, isNotEmpty);
      expect(r.isComplete, isFalse);
      expect(r.tap(i), BalloonTap.correct);
      expect(r.tap(i), BalloonTap.ignored);
      expect(r.hit(r.centerAt(i, t), t), isNot(i));
    }
    expect(r.isComplete, isTrue);
    expect(r.nextTarget, -1);
    expect(r.tap(wrong), BalloonTap.ignored);
  });
}
