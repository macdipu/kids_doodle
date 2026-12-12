import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_kids_doodle/core/drag_game/drag_board.dart';
import 'package:smart_kids_doodle/core/games/balloon_pop.dart';
import 'package:smart_kids_doodle/core/games/game_data.dart';
import 'package:smart_kids_doodle/core/games/game_definition.dart';
import 'package:smart_kids_doodle/core/games/game_demo.dart';
import 'package:smart_kids_doodle/core/games/game_registry.dart';
import 'package:smart_kids_doodle/core/games/game_session.dart';
import 'package:smart_kids_doodle/core/games/memory_cards.dart';
import 'package:smart_kids_doodle/core/games/word_picture.dart';

const board = Size(400, 700);

GameData shipped(String pack, String id) => GameData.fromJson(
  jsonDecode(File('assets/packs/$pack/games/$id.json').readAsStringSync())
      as Map<String, dynamic>,
);

GameSession session(String pack, String id) => GameSession(
  definition: GameRegistry.of(id)!,
  data: shipped(pack, id),
  rng: Random(1),
);

void main() {
  group('frames', () {
    const drag = DragDemo(
      pieceId: 'p',
      from: Offset(100, 600),
      to: Offset(300, 100),
    );

    test('a drag presses the piece, carries it part way, never there', () {
      expect(drag.frameAt(0).hand, drag.from);
      expect(drag.frameAt(0).carry, isNull);
      expect(drag.frameAt(0.3).pressed, isTrue);
      expect(drag.frameAt(0.3).carry, isNotNull);
      final furthest = drag.frameAt(0.8).carry!;
      expect((furthest - drag.stop).distance, lessThan(1));
      // It stops short of the target, so the move is the child's to make.
      expect((drag.stop - drag.to).distance, greaterThan(100));
      // Then it lets go (the piece goes home) and fades out.
      expect(drag.frameAt(0.9).carry, isNull);
      expect(drag.frameAt(1).opacity, closeTo(0, 1e-9));
    });

    test('a tap comes in, presses once on the spot and fades', () {
      const tap = TapDemo(Offset(50, 50));
      expect(tap.frameAt(0).hand, const Offset(50, 50) + TapDemo.approach);
      expect(tap.frameAt(0.45).hand, const Offset(50, 50));
      expect(tap.frameAt(0.45).pressed, isTrue);
      expect(tap.frameAt(0.65).pressed, isFalse);
      expect(tap.frameAt(1).opacity, closeTo(0, 1e-9));
      expect(tap.frameAt(0.45).carry, isNull);
    });
  });

  test('DemoStyle.parse reads the game file value', () {
    expect(DemoStyle.parse('neutral'), DemoStyle.neutral);
    expect(DemoStyle.parse('answer'), DemoStyle.answer);
    expect(DemoStyle.parse('none'), DemoStyle.none);
    expect(DemoStyle.parse('wiggle'), isNull);
    expect(DemoStyle.parse(null), isNull);
  });

  test('games whose answer is one pick declare a neutral demo in data', () {
    for (final (pack, id) in const [
      ('nature', 'letter_picture'),
      ('nature', 'word_picture'),
      ('nature', 'odd_one_out'),
      ('nature', 'sound_safari'),
      ('script_latin', 'missing_letter'),
      ('script_latin', 'missing_number'),
      ('script_latin', 'feed_monster'),
    ]) {
      expect(session(pack, id).demoStyle, DemoStyle.neutral, reason: id);
    }
    expect(session('script_latin', 'shape_sorter').demoStyle, DemoStyle.answer);
    expect(session('script_latin', 'memory_cards').demoStyle, DemoStyle.answer);
  });

  test('drag answer: the first piece at home, toward its own target', () {
    final s = session('script_latin', 'shape_sorter');
    final round = s.startRound(board) as RoundSpec;
    final b = DragBoard(round.spec);
    final demo = s.demoFor(round, size: board, board: b)! as DragDemo;
    final piece = b.spec.pieces.firstWhere((p) => p.id == demo.pieceId);
    final target = b.spec.targets.firstWhere((t) => t.center == demo.to);
    expect(demo.from, piece.home);
    expect(b.spec.matches(piece, target), isTrue);
    // Placing that piece moves the demo on to the next one.
    b
      ..pointerDown(1, piece.home)
      ..pointerMove(1, target.center + const Offset(0, DragBoard.liftOffset))
      ..pointerUp(1);
    expect(b.isPlaced(piece), isTrue);
    final next = s.demoFor(round, size: board, board: b)! as DragDemo;
    expect(next.pieceId, isNot(piece.id));
  });

  test('drag neutral: a piece is lifted toward the middle of the targets', () {
    final s = session('script_latin', 'feed_monster');
    final round = s.startRound(board) as RoundSpec;
    final b = DragBoard(round.spec);
    final demo = s.demoFor(round, size: board, board: b)! as DragDemo;
    var mid = Offset.zero;
    for (final t in b.spec.targets) {
      mid += t.center;
    }
    mid /= b.spec.targets.length.toDouble();
    expect(demo.to, mid);
    expect(demo.pieceId, b.spec.pieces.first.id);
  });

  test('letter to picture: neutral taps between two pictures, on none', () {
    final s = session('nature', 'letter_picture');
    final data = s.data.forCard('latin_B');
    final round = const WordPictureGame(id: 'letter_picture')
        .buildRound(data, 1, Random(2), board);
    final demo = s.demoFor(round, size: board)! as TapDemo;
    for (final c in round.choices) {
      expect(c.rect.contains(demo.at), isFalse, reason: c.cardId);
    }
    // The answer demo would press the right picture.
    final answer = round.answerDemo()! as TapDemo;
    expect(answer.at, round.choices[round.answerIndex].center);
  });

  test('memory: the first card face down, then the next one', () {
    final s = session('script_latin', 'memory_cards');
    final round = s.startRound(board) as MemoryRound;
    expect(
      (s.demoFor(round, size: board)! as TapDemo).at,
      round.cards.first.center,
    );
    round.tap(0);
    expect(
      (s.demoFor(round, size: board)! as TapDemo).at,
      round.cards[1].center,
    );
  });

  test('balloons fly, so the hand taps the middle of the sky', () {
    final s = session('script_latin', 'balloon_pop');
    final round = GameRegistry.of('balloon_pop')!.buildRound(
      s.data.forCard('latin_A'),
      1,
      Random(1),
      board,
    ) as BalloonPopRound;
    final demo = s.demoFor(round, size: board)! as TapDemo;
    expect(demo.at.dy, greaterThan(round.skyTop));
    expect(demo.at.dx, board.width / 2);
  });

  test('"none" shows no hand', () {
    final data = GameData.fromJson({
      ...shipped('script_latin', 'memory_cards').extra,
      'demo': 'none',
    });
    final s = GameSession(
      definition: GameRegistry.of('memory_cards')!,
      data: data,
      rng: Random(1),
    );
    expect(s.demoFor(s.startRound(board), size: board), isNull);
  });
}
