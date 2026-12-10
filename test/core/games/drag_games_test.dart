import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_kids_doodle/core/drag_game/drag_board.dart';
import 'package:smart_kids_doodle/core/drag_game/drag_models.dart';
import 'package:smart_kids_doodle/core/drag_game/drop_resolver.dart';
import 'package:smart_kids_doodle/core/games/color_sort.dart';
import 'package:smart_kids_doodle/core/games/game_data.dart';
import 'package:smart_kids_doodle/core/games/game_definition.dart';
import 'package:smart_kids_doodle/core/games/game_registry.dart';

/// Rounds are built from the shipped `games/*.json`, so a content change
/// that breaks a layout fails here (as the tracing fixtures do).
GameData shipped(String id) => GameData.fromJson(
  jsonDecode(
    File('assets/packs/script_latin/games/$id.json').readAsStringSync(),
  ) as Map<String, dynamic>,
);

/// Board sizes: a small phone, a phone, a tablet (dp, after the host's
/// padding).
const boards = [Size(320, 500), Size(400, 700), Size(900, 1100)];

void main() {
  group('every registered game, every level, every board', () {
    for (final entry in GameRegistry.games.entries) {
      test(entry.key, () {
        final data = shipped(entry.key);
        for (final board in boards) {
          for (var level = 1; level <= data.maxLevel; level++) {
            final r = entry.value.buildRound(data, level, Random(level), board);
            final why = '${entry.key} level $level on $board';
            final area = Offset.zero & board;
            for (final p in r.spec.pieces) {
              expect(p.size, greaterThanOrEqualTo(Piece.minPieceSize));
              final rect = Rect.fromCenter(
                center: p.home,
                width: p.size,
                height: p.size,
              );
              expect(area.contains(rect.topLeft), isTrue, reason: why);
              expect(
                area.contains(rect.bottomRight - const Offset(1, 1)),
                isTrue,
                reason: why,
              );
              expect(
                r.spec.targets.where((t) => r.spec.matches(p, t)),
                hasLength(1),
                reason: why,
              );
            }
            // Pieces at rest never overlap, so a touch picks the one under
            // the finger.
            for (var i = 0; i < r.spec.pieces.length; i++) {
              for (var k = i + 1; k < r.spec.pieces.length; k++) {
                final a = r.spec.pieces[i];
                final b = r.spec.pieces[k];
                expect(
                  (a.home - b.home).distance,
                  greaterThanOrEqualTo(Piece.minPieceSize),
                  reason: why,
                );
              }
            }
            // A clean run through the board completes the round.
            final board0 = DragBoard(r.spec);
            var pointer = 0;
            for (final p in r.spec.pieces) {
              final t = r.spec.targets.firstWhere((t) => r.spec.matches(p, t));
              board0.pointerDown(++pointer, p.home);
              board0.pointerMove(
                pointer,
                t.center + const Offset(0, DragBoard.liftOffset),
              );
              expect(board0.pointerUp(pointer)!.kind, DropKind.correct);
            }
            expect(board0.isComplete, isTrue, reason: why);
          }
        }
      });
    }
  });

  group('ShadowMatchGame', () {
    test('targets are silhouettes of the same shapes, never turned', () {
      final data = shipped('shadow_match');
      final game = GameRegistry.of('shadow_match')!;
      for (var level = 1; level <= data.maxLevel; level++) {
        final r = game.buildRound(data, level, Random(7), boards[1]);
        expect(r.targetRotations, isEmpty);
        expect(
          r.spec.targets.map((t) => t.payload).toSet(),
          (data.level(level)['shapes'] as List).toSet(),
        );
        for (final t in r.spec.targets) {
          expect(r.looks[t.id]!.style, LookStyle.silhouette);
          expect(r.looks[t.id]!.shape, t.payload);
        }
      }
    });
  });

  group('ColorSortGame', () {
    final data = shipped('color_sort');
    const game = ColorSortGame();

    test('2 colours, then 4, then shades; items per colour', () {
      final counts = [
        for (var level = 1; level <= 3; level++)
          game.buildRound(data, level, Random(level), boards[1]),
      ];
      expect(counts.map((r) => r.spec.targets.length), [2, 4, 3]);
      expect(counts.map((r) => r.spec.pieces.length), [4, 8, 6]);
      expect(
        counts[2].spec.targets.map((t) => t.payload),
        containsAll(<String>['light blue', 'blue', 'dark blue']),
      );
    });

    test('a bucket takes every item of its colour and only those', () {
      final r = game.buildRound(data, 2, Random(3), boards[1]);
      for (final t in r.spec.targets) {
        final mine = r.spec.pieces.where((p) => r.spec.matches(p, t));
        expect(mine, hasLength(2));
        final look = r.looks[t.id]!;
        expect(look.style, LookStyle.bucket);
        for (final p in mine) {
          expect(r.looks[p.id]!.color, look.color);
        }
      }
    });

    test('items of one colour have different shapes', () {
      final r = game.buildRound(data, 2, Random(5), boards[1]);
      for (final t in r.spec.targets) {
        final shapes = r.spec.pieces
            .where((p) => r.spec.matches(p, t))
            .map((p) => r.looks[p.id]!.shape);
        expect(shapes.toSet(), hasLength(shapes.length));
      }
    });

    test('placed items are listed per bucket in drop order', () {
      final r = game.buildRound(data, 1, Random(1), boards[1]);
      final b = DragBoard(r.spec);
      final t = r.spec.targets.first;
      final mine = r.spec.pieces.where((p) => r.spec.matches(p, t)).toList();
      var pointer = 0;
      for (final p in mine.reversed) {
        b
          ..pointerDown(++pointer, p.home)
          ..pointerMove(
            pointer,
            t.center + const Offset(0, DragBoard.liftOffset),
          )
          ..pointerUp(pointer);
      }
      expect(b.placedIdsOn(t.id), mine.reversed.map((p) => p.id).toList());
    });

    test('parseRgb', () {
      expect(ColorSortGame.parseRgb('#E53935'), const Color(0xFFE53935));
    });
  });

  group('SizeOrderGame', () {
    final data = shipped('size_order');
    final game = GameRegistry.of('size_order')!;

    test('3, then 4, then 5 sizes; outlines grow left to right', () {
      for (var level = 1; level <= 3; level++) {
        final r = game.buildRound(data, level, Random(level), boards[0]);
        expect(r.spec.targets, hasLength(level + 2));
        final slots = [...r.spec.targets]
          ..sort((a, b) => a.center.dx.compareTo(b.center.dx));
        final drawn = [for (final t in slots) t.size * r.looks[t.id]!.scale];
        for (var i = 1; i < drawn.length; i++) {
          expect(drawn[i], greaterThan(drawn[i - 1]));
        }
      }
    });

    test('a piece is drawn at the size of its outline', () {
      final r = game.buildRound(data, 3, Random(4), boards[0]);
      for (final p in r.spec.pieces) {
        final t = r.spec.targets.firstWhere((t) => r.spec.matches(p, t));
        expect(
          p.size * r.looks[p.id]!.scale,
          closeTo(t.size * r.looks[t.id]!.scale, 1e-9),
        );
      }
    });
  });

  group('NumberTrainGame', () {
    final data = shipped('number_train');
    final game = GameRegistry.of('number_train')!;

    List<int> carNumbers(RoundSpec r) {
      final cars = <(double, int)>[
        for (final t in r.spec.targets)
          (t.center.dx, int.parse(t.payload! as String)),
        for (final d in r.decorations)
          if (d.look.label != null) (d.center.dx, int.parse(d.look.label!)),
      ]..sort((a, b) => a.$1.compareTo(b.$1));
      return [for (final c in cars) c.$2];
    }

    test('level 1 is 1 to 5 with every car empty', () {
      final r = game.buildRound(data, 1, Random(1), boards[1]);
      expect(carNumbers(r), [1, 2, 3, 4, 5]);
      expect(r.spec.pieces, hasLength(5));
    });

    test('level 2 is a counting run inside 1 to 10', () {
      for (var seed = 0; seed < 30; seed++) {
        final nums = carNumbers(
          game.buildRound(data, 2, Random(seed), boards[1]),
        );
        expect(nums, hasLength(5));
        expect(nums.first, inInclusiveRange(1, 6));
        for (var i = 1; i < nums.length; i++) {
          expect(nums[i], nums[i - 1] + 1);
        }
      }
    });

    test('level 3 fills in all but 2 cars; blocks match their numbers', () {
      final r = game.buildRound(data, 3, Random(9), boards[1]);
      expect(r.spec.targets, hasLength(2));
      expect(r.spec.pieces, hasLength(2));
      expect(carNumbers(r), hasLength(5));
      for (final p in r.spec.pieces) {
        expect(r.looks[p.id]!.label, p.payload);
      }
      // The engine leads the train.
      expect(r.decorations.first.look.shape, 'engine');
    });
  });
}
