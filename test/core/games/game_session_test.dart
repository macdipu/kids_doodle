import 'dart:math';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_kids_doodle/core/drag_game/drag_board.dart';
import 'package:smart_kids_doodle/core/drag_game/drag_models.dart';
import 'package:smart_kids_doodle/core/drag_game/drop_resolver.dart';
import 'package:smart_kids_doodle/core/games/difficulty_policy.dart';
import 'package:smart_kids_doodle/core/games/game_data.dart';
import 'package:smart_kids_doodle/core/games/game_definition.dart';
import 'package:smart_kids_doodle/core/games/game_session.dart';
import 'package:smart_kids_doodle/core/games/shape_sorter.dart';

const board = Size(400, 700);

GameData data() => GameData.fromJson({
  'id': 'shape_sorter',
  'levels': [
    {
      'shapes': ['circle', 'square', 'triangle'],
      'rotatedHoles': false,
    },
    {
      'shapes': ['circle', 'square', 'triangle', 'star', 'heart', 'diamond'],
      'rotatedHoles': false,
    },
    {
      'shapes': ['circle', 'square', 'triangle', 'star', 'heart', 'diamond'],
      'rotatedHoles': true,
    },
  ],
});

void main() {
  group('DifficultyPolicy', () {
    const p = DifficultyPolicy();
    test('3 in a row goes up, 2 misses goes down, clamped', () {
      expect(p.next(level: 1, streak: 3, roundMisses: 0), 2);
      expect(p.next(level: 3, streak: 9, roundMisses: 0), 3);
      expect(p.next(level: 2, streak: 0, roundMisses: 2), 1);
      expect(p.next(level: 1, streak: 0, roundMisses: 5), 1);
      expect(p.next(level: 2, streak: 2, roundMisses: 1), 2);
    });
    test('stars by misses', () {
      expect(p.starsFor(0), 3);
      expect(p.starsFor(1), 3);
      expect(p.starsFor(2), 2);
      expect(p.starsFor(4), 2);
      expect(p.starsFor(5), 1);
    });
  });

  group('ShapeSorterGame', () {
    const game = ShapeSorterGame();
    test('every level has a matching hole per piece, pieces >= 72 dp', () {
      for (var level = 1; level <= 3; level++) {
        final r = game.buildRound(data(), level, Random(level), board);
        expect(r.spec.pieces.length, r.spec.targets.length);
        for (final piece in r.spec.pieces) {
          expect(piece.size, greaterThanOrEqualTo(Piece.minPieceSize));
          expect(
            r.spec.targets.where((t) => r.spec.matches(piece, t)),
            hasLength(1),
          );
          expect(
            Rect.fromLTWH(0, 0, board.width, board.height).contains(piece.home),
            isTrue,
          );
        }
      }
    });
    test('level 3 rotates holes, levels 1-2 do not', () {
      expect(
        game.buildRound(data(), 1, Random(1), board).targetRotations,
        isEmpty,
      );
      expect(
        game.buildRound(data(), 3, Random(1), board).targetRotations,
        hasLength(6),
      );
    });
    test('pieces are not placed on narrow phones off the board', () {
      const narrow = Size(320, 560);
      final r = game.buildRound(data(), 2, Random(2), narrow);
      for (final p in [...r.spec.pieces]) {
        expect(p.home.dx - p.size / 2, greaterThanOrEqualTo(0));
        expect(p.home.dx + p.size / 2, lessThanOrEqualTo(narrow.width));
      }
    });
  });

  group('GameSession', () {
    GameSession make() => GameSession(
      definition: const ShapeSorterGame(),
      data: data(),
      rng: Random(3),
    );

    test('clean session: 3 rounds, 3 stars, level climbs', () {
      final s = make();
      for (var i = 0; i < 3; i++) {
        s.startRound(board);
        for (var k = 0; k < 3; k++) {
          s.correct();
        }
        s.roundComplete();
      }
      expect(s.isFinished, isTrue);
      expect(s.stars, 3);
      expect(s.level, 3);
    });

    test('hint after the second miss in a round, cleared on correct', () {
      final s = make()..startRound(board);
      const piece = Piece(id: 'p', home: Offset.zero, size: 80);
      s.wrong(piece.id);
      expect(s.hintPieceId, isNull);
      s.wrong(piece.id);
      expect(s.hintPieceId, 'p');
      s.correct();
      expect(s.hintPieceId, isNull);
    });

    test('two misses drop the level; no fail state', () {
      final s = GameSession(
        definition: const ShapeSorterGame(),
        data: data(),
        rng: Random(1),
        startLevel: 2,
      )..startRound(board);
      const piece = Piece(id: 'p', home: Offset.zero, size: 80);
      for (var i = 0; i < 9; i++) {
        s.wrong(piece.id);
      }
      s.roundComplete();
      expect(s.level, 1);
      expect(s.stars, 1);
      expect(s.isFinished, isFalse);
    });

    test('a full simulated round through the board completes', () {
      final s = make();
      final r = s.startRound(board) as RoundSpec;
      final b = DragBoard(r.spec);
      var id = 0;
      for (final piece in r.spec.pieces) {
        final target = r.spec.targets.firstWhere(
          (t) => r.spec.matches(piece, t),
        );
        id++;
        b.pointerDown(id, piece.home);
        b.pointerMove(
          id,
          target.center + const Offset(0, DragBoard.liftOffset),
        );
        expect(b.pointerUp(id)!.kind, DropKind.correct);
      }
      expect(b.isComplete, isTrue);
    });
  });
}
