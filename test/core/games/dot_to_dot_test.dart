import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_kids_doodle/core/games/dot_to_dot.dart';
import 'package:smart_kids_doodle/core/games/game_data.dart';

GameData shipped() => GameData.fromJson(
  jsonDecode(
    File('assets/packs/script_latin/games/dot_to_dot.json').readAsStringSync(),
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
  const game = DotToDotGame();
  final names = [
    for (final p
        in (data.extra['pictures'] as List).cast<Map<String, dynamic>>())
      p['name'],
  ];

  test('every shape on every board: dots inside the board, apart enough '
      'to see, and the next dot always wins a touch on it', () {
    for (var level = 1; level <= data.maxLevel; level++) {
      for (final board in boards) {
        for (final name in names) {
          // Build until this shape comes up (levels pick at random).
          for (var seed = 0; seed < 60; seed++) {
            final r = game.buildRound(data, level, Random(seed), board);
            if (r.name != name) continue;
            for (var i = 0; i < r.dots.length; i++) {
              final d = r.dots[i];
              expect(d.dx, inInclusiveRange(0, board.width));
              expect(d.dy, inInclusiveRange(0, board.height));
              for (var j = i + 1; j < r.dots.length; j++) {
                expect(
                  (d - r.dots[j]).distance,
                  greaterThan(30),
                  reason: '$name $i-$j on $board',
                );
              }
            }
            break;
          }
        }
      }
    }
  });

  test('dots in order join; a touch on another dot is a miss; a joined '
      'dot again is ignored; the last finishes', () {
    final r = game.buildRound(data, 1, Random(1), const Size(400, 700));
    expect(r.guided, isTrue);
    expect(r.next, 0);
    final last = r.dots.length - 1;
    expect(r.tap(r.dotAt(r.dots[last])), DotTap.wrong);
    for (var i = 0; i < r.dots.length; i++) {
      // A touch a little off the dot still finds it.
      final p = r.dots[i] + const Offset(12, -10);
      expect(r.dotAt(p), i);
      expect(r.tap(r.dotAt(p)), DotTap.correct);
      if (i > 0) expect(r.tap(i - 1), DotTap.ignored);
    }
    expect(r.isComplete, isTrue);
    expect(r.next, -1);
    expect(r.tap(0), DotTap.ignored);
    // Far from every dot: nothing.
    expect(r.dotAt(const Offset(-500, -500)), -1);
  });

  test('levels 2 and 3 are not guided', () {
    for (final level in [2, 3]) {
      final r = game.buildRound(data, level, Random(1), const Size(400, 700));
      expect(r.guided, isFalse);
    }
  });
}
