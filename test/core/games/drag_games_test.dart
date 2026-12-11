import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_kids_doodle/core/drag_game/drag_board.dart';
import 'package:smart_kids_doodle/core/drag_game/drag_models.dart';
import 'package:smart_kids_doodle/core/drag_game/drop_resolver.dart';
import 'package:smart_kids_doodle/core/games/build_picture.dart';
import 'package:smart_kids_doodle/core/games/color_sort.dart';
import 'package:smart_kids_doodle/core/games/count_drop.dart';
import 'package:smart_kids_doodle/core/games/feed_monster.dart';
import 'package:smart_kids_doodle/core/games/game_data.dart';
import 'package:smart_kids_doodle/core/games/game_definition.dart';
import 'package:smart_kids_doodle/core/games/game_registry.dart';
import 'package:smart_kids_doodle/core/games/number_train.dart';
import 'package:smart_kids_doodle/core/games/picture_sort.dart';
import 'package:smart_kids_doodle/core/games/shadow_match.dart';
import 'package:smart_kids_doodle/core/games/shape_sorter.dart';
import 'package:smart_kids_doodle/core/games/size_order.dart';

/// Rounds are built from the shipped `games/*.json`, so a content change
/// that breaks a layout fails here (as the tracing fixtures do).
GameData shipped(String id) => GameData.fromJson(
  jsonDecode(
    [
      'assets/packs/script_latin/games/$id.json',
      'assets/packs/nature/games/$id.json',
    ].map(File.new).firstWhere((f) => f.existsSync()).readAsStringSync(),
  ) as Map<String, dynamic>,
);

/// Board sizes: a small phone, a phone, a tablet (dp, after the host's
/// padding).
const boards = [Size(320, 500), Size(400, 700), Size(900, 1100)];

void main() {
  group('every registered game, every level, every board', () {
    for (final entry in GameRegistry.games.entries) {
      final game = entry.value;
      if (game is! DragGameDefinition) continue;
      test(entry.key, () {
        final data = shipped(entry.key);
        for (final board in boards) {
          for (var level = 1; level <= data.maxLevel; level++) {
            // Several seeds, so every picture and number range is built.
            for (var seed = 0; seed < 8; seed++) {
              checkRound(
                game.buildRound(data, level, Random(seed), board),
                board,
                '${entry.key} level $level seed $seed on $board',
              );
            }
          }
        }
      });
    }
  });

  group('ShadowMatchGame', () {
    test('targets are silhouettes of the same shapes, never turned', () {
      final data = shipped('shadow_match');
      const game = ShadowMatchGame();
      for (var level = 1; level <= 3; level++) {
        final r = game.buildRound(data, level, Random(7), boards[1]);
        expect(r.targetRotations, isEmpty);
        expect(
          r.spec.targets.map((t) => t.payload).toSet(),
          (data.level(level)['shapes'] as List).toSet(),
        );
        for (final t in r.spec.targets) {
          expect(r.looks[t.id]!.style, LookStyle.silhouette);
          expect(r.looks[t.id]!.shape, t.payload);
          expect(r.looks[t.id]!.color, ShadowMatchGame.silhouetteColor);
        }
      }
    });

    test('the colour level: shadows in a dark shade of each colour', () {
      final data = shipped('shadow_match');
      expect(data.maxLevel, 4);
      final r = const ShadowMatchGame().buildRound(
        data,
        4,
        Random(3),
        boards[1],
      );
      expect(r.spec.targets.map((t) => t.payload).toSet(), {
        'red circle', 'red star', 'red heart', //
        'blue circle', 'blue star', 'blue heart',
      });
      for (final t in r.spec.targets) {
        final look = r.looks[t.id]!;
        expect(look.style, LookStyle.silhouette);
        expect((t.payload! as String).endsWith(look.shape), isTrue);
        final piece = r.spec.pieces.firstWhere((p) => p.payload == t.payload);
        expect(look.color, ShadowMatchGame.shadowOf(r.looks[piece.id]!.color));
        expect(look.color, isNot(ShadowMatchGame.silhouetteColor));
      }
    });
  });

  group('ShapeSorterGame colour level', () {
    final data = shipped('shape_sorter');
    const game = ShapeSorterGame();

    test('every shape in every colour; a piece fits only its own hole', () {
      expect(data.maxLevel, 4);
      final r = game.buildRound(data, 4, Random(5), boards[0]);
      expect(r.spec.pieces, hasLength(6));
      expect(r.targetRotations, isEmpty);
      const red = Color(0xFFE53935);
      const blue = Color(0xFF1E88E5);
      for (final piece in r.spec.pieces) {
        final fits = r.spec.targets.where((t) => r.spec.matches(piece, t));
        expect(fits, hasLength(1));
        final hole = r.looks[fits.single.id]!;
        final look = r.looks[piece.id]!;
        expect(hole.style, LookStyle.rim);
        expect(hole.shape, look.shape);
        expect(hole.color, look.color);
        expect(
          look.color,
          (piece.payload! as String).startsWith('red') ? red : blue,
        );
      }
      // Same shape, other colour: no fit.
      final redCircle = r.spec.pieces.firstWhere(
        (p) => p.payload == 'red circle',
      );
      final blueHole = r.spec.targets.firstWhere(
        (t) => t.payload == 'blue circle',
      );
      expect(r.spec.matches(redCircle, blueHole), isFalse);
    });

    test('plain levels keep their default looks', () {
      for (var level = 1; level <= 3; level++) {
        expect(
          game.buildRound(data, level, Random(1), boards[1]).looks,
          isEmpty,
        );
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

    test(
      'played from a colour card, levels 1 and 2 always have its colour',
      () {
        final cardColors = (data.extra['cardColors'] as Map)
            .cast<String, Map<String, dynamic>>();
        expect(cardColors, hasLength(10));
        for (final MapEntry(key: card, value: c) in cardColors.entries) {
          final forCard = data.forCard(card);
          for (var seed = 0; seed < 8; seed++) {
            for (final (level, count) in [(1, 2), (2, 4)]) {
              final r = game.buildRound(
                forCard,
                level,
                Random(seed),
                boards[0],
              );
              final names = r.spec.targets.map((t) => t.payload).toList();
              expect(names, contains(c['name']), reason: '$card level $level');
              expect(names, hasLength(count));
              expect(names.toSet(), hasLength(count));
              final bucket = r.spec.targets.firstWhere(
                (t) => t.payload == c['name'],
              );
              expect(
                r.looks[bucket.id]!.color,
                ColorSortGame.parseRgb(c['rgb'] as String),
              );
              checkRound(r, boards[0], '$card level $level seed $seed');
            }
          }
          // Shades of blue stay shades of blue.
          final shades = game.buildRound(forCard, 3, Random(1), boards[1]);
          expect(shades.spec.targets.map((t) => t.payload).toSet(), {
            'light blue',
            'blue',
            'dark blue',
          });
        }
        // Red and blue are already in level 1: nothing is swapped.
        final red = game.buildRound(
          data.forCard('colors_red'),
          1,
          Random(2),
          boards[1],
        );
        expect(red.spec.targets.map((t) => t.payload).toSet(), {'red', 'blue'});
      },
    );

    test('parseRgb', () {
      expect(ColorSortGame.parseRgb('#E53935'), const Color(0xFFE53935));
    });
  });

  group('SizeOrderGame', () {
    final data = shipped('size_order');
    const game = SizeOrderGame();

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
    const game = NumberTrainGame();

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

  group('CountDropGame', () {
    final data = shipped('count_drop');
    const game = CountDropGame();

    test('basket shows and says the number; spares are left over', () {
      for (var seed = 0; seed < 20; seed++) {
        final r = game.buildRound(data, 1, Random(seed), boards[1]);
        final basket = r.spec.targets.single;
        final n = basket.capacity;
        expect(n, inInclusiveRange(1, 5));
        expect(r.looks[basket.id]!.label, '$n');
        expect(r.prompt, '$n');
        expect(r.spec.completeAt, n);
        expect(r.spec.pieces, hasLength(n + 2));
      }
    });

    test('counts aloud on each drop and stops at the number', () {
      final r = game.buildRound(data, 2, Random(4), boards[1]);
      final b = DragBoard(r.spec);
      final basket = r.spec.targets.single;
      final said = <String>[];
      var pointer = 0;
      for (final p in r.spec.pieces) {
        b
          ..pointerDown(++pointer, p.home)
          ..pointerMove(
            pointer,
            basket.center + const Offset(0, DragBoard.liftOffset),
          );
        final kind = b.pointerUp(pointer)!.kind;
        if (kind == DropKind.correct) said.add(r.sayOnCorrect!(b, p)!);
      }
      final n = basket.capacity;
      expect(said, [for (var i = 1; i <= n; i++) '$i']);
      expect(b.isComplete, isTrue);
      // The spares found the basket full and went home.
      expect(b.placedIdsOn(basket.id), hasLength(n));
    });

    test('level 3 starts with some in the basket; the child adds the rest', () {
      for (var seed = 0; seed < 20; seed++) {
        final r = game.buildRound(data, 3, Random(seed), boards[0]);
        if (r.spec.targets.single.id != CountDropGame.basketId) continue;
        final n = r.spec.targets.single.capacity;
        final given = r.spec.initiallyPlaced.length;
        expect(given, inInclusiveRange(1, min(4, n - 1)));
        final b = DragBoard(r.spec);
        expect(b.placedIdsOn(CountDropGame.basketId), hasLength(given));
        expect(b.isComplete, isFalse);
      }
    });

    test('level 3 also takes away, counting down to the number', () {
      final rounds = [
        for (var seed = 0; seed < 20; seed++)
          game.buildRound(data, 3, Random(seed), boards[0]),
      ];
      final takes = rounds
          .where((r) => r.spec.targets.single.id == CountDropGame.trayId)
          .toList();
      expect(takes, isNotEmpty);
      expect(takes.length, lessThan(rounds.length));
      for (final r in takes) {
        final tray = r.spec.targets.single;
        final remove = tray.capacity;
        final start = r.spec.pieces.length;
        final n = start - remove;
        expect(n, inInclusiveRange(1, 5));
        expect(remove, inInclusiveRange(1, 3));
        expect(r.prompt, '$n');
        expect(r.decorations.last.look.label, '$n');
        final b = DragBoard(r.spec);
        final said = <String>[];
        var pointer = 0;
        for (final p in r.spec.pieces) {
          b
            ..pointerDown(++pointer, p.home)
            ..pointerMove(
              pointer,
              tray.center + const Offset(0, DragBoard.liftOffset),
            );
          if (b.pointerUp(pointer)!.kind == DropKind.correct) {
            said.add(r.sayOnCorrect!(b, p)!);
          }
        }
        expect(said, [for (var k = start - 1; k >= n; k--) '$k']);
        expect(b.isComplete, isTrue);
        // The tray takes only the extra ones.
        expect(b.placedIdsOn(tray.id), hasLength(remove));
      }
    });
  });

  group('BuildPictureGame', () {
    final data = shipped('build_picture');
    const game = BuildPictureGame();

    test('guided levels outline slots; the free level shows a shadow', () {
      for (var level = 1; level <= 3; level++) {
        final r = game.buildRound(data, level, Random(level), boards[1]);
        for (final t in r.spec.targets) {
          expect(
            r.looks[t.id]!.style,
            level < 3 ? isNull : LookStyle.silhouette,
          );
        }
      }
    });

    test('two wheels never share one slot', () {
      // Find a car round, then drop both wheels on the same slot.
      for (var seed = 0; seed < 40; seed++) {
        final r = game.buildRound(data, 2, Random(seed), boards[1]);
        final wheels = r.spec.pieces.where((p) => p.payload == 'circle');
        if (r.spec.targets.length != 3 || wheels.length != 2) continue;
        final slot = r.spec.targets.firstWhere((t) => t.payload == 'circle');
        final b = DragBoard(r.spec);
        var pointer = 0;
        final kinds = [
          for (final w in wheels)
            (b
                  ..pointerDown(++pointer, w.home)
                  ..pointerMove(
                    pointer,
                    slot.center + const Offset(0, DragBoard.liftOffset),
                  ))
                .pointerUp(pointer)!
                .target
                ?.id,
        ];
        expect(kinds.first, slot.id);
        // The second goes to the other wheel slot (in range) or home.
        expect(kinds.last, isNot(slot.id));
        return;
      }
      fail('no car round built');
    });
  });

  group('PictureSortGame', () {
    final data = shipped('picture_sort');
    const game = PictureSortGame();
    final colorOf = {
      for (final c
          in (data.extra['colors'] as List).cast<Map<String, dynamic>>())
        for (final p in (c['pictures'] as List).cast<String>())
          p: c['name'] as String,
    };

    test('2, 3 then 4 colours; two pictures of each', () {
      final rounds = [
        for (var level = 1; level <= 3; level++)
          game.buildRound(data, level, Random(level), boards[1]),
      ];
      expect(rounds.map((r) => r.spec.targets.length), [2, 3, 4]);
      expect(rounds.map((r) => r.spec.pieces.length), [4, 6, 8]);
    });

    test('pieces are distinct pictures, each sorted into its own colour', () {
      for (var seed = 0; seed < 20; seed++) {
        final r = game.buildRound(data, 3, Random(seed), boards[1]);
        final ids = r.spec.pieces.map((p) => p.id).toList();
        expect(ids.toSet(), hasLength(ids.length));
        for (final p in r.spec.pieces) {
          expect(r.looks[p.id]!.picture, p.id);
          final right = r.spec.targets.where((t) => r.spec.matches(p, t));
          expect(right, hasLength(1));
          expect(right.single.payload, colorOf[p.id]);
          expect(r.looks[right.single.id]!.style, LookStyle.bucket);
        }
      }
    });

    test('played from a colour card, its colour is always a bucket', () {
      final colors = (data.extra['colors'] as List)
          .cast<Map<String, dynamic>>();
      // Every one of the ten colour cards has pictures to sort.
      expect(colors.map((c) => c['card']).toSet(), hasLength(10));
      for (final c in colors) {
        final forCard = data.forCard(c['card'] as String);
        for (var level = 1; level <= data.maxLevel; level++) {
          for (var seed = 0; seed < 8; seed++) {
            final r = game.buildRound(forCard, level, Random(seed), boards[1]);
            expect(
              r.spec.targets.map((t) => t.payload),
              contains(c['name']),
              reason: '${c['card']} level $level seed $seed',
            );
          }
        }
      }
      // From a picture card, any colours may come.
      final seen = {
        for (var seed = 0; seed < 30; seed++)
          ...game
              .buildRound(
                data.forCard('fruits_apple'),
                1,
                Random(seed),
                boards[1],
              )
              .spec
              .targets
              .map((t) => t.payload),
      };
      expect(seen.length, greaterThan(2));
    });
  });

  group('FeedMonsterGame', () {
    final data = shipped('feed_monster');
    const game = FeedMonsterGame();

    test('played from B, B is called; only B cookies feed the monster, and '
        'the round ends when they are all eaten', () {
      for (var level = 1; level <= 3; level++) {
        final spec = data.level(level);
        final r = game.buildRound(
          data.forCard('latin_B'),
          level,
          Random(level),
          boards[1],
        );
        expect(r.prompt, 'B');
        final mouth = r.spec.targets.single;
        expect(r.looks[mouth.id]!.style, LookStyle.mouth);
        expect(r.spec.pieces, hasLength(spec['foods']));
        final right = r.spec.pieces.where((p) => r.spec.matches(p, mouth));
        expect(right, hasLength(spec['right']));
        expect(r.spec.completeAt, spec['right']);
        for (final p in right) {
          expect(r.looks[p.id]!.label, 'B');
        }
        for (final p in r.spec.pieces.where((p) => !right.contains(p))) {
          expect(r.looks[p.id]!.label, isNot('B'));
          expect(r.looks[p.id]!.label, matches(RegExp(r'^[A-Z]$')));
        }
      }
    });

    test('played from 7, the cookies carry numbers', () {
      final r = game.buildRound(
        data.forCard('latin_7'),
        2,
        Random(1),
        boards[1],
      );
      expect(r.prompt, '7');
      for (final p in r.spec.pieces) {
        expect(int.tryParse(r.looks[p.id]!.label!), isNotNull);
      }
    });
  });
}

/// Pieces fit the board and do not overlap at rest, every piece has a
/// target, and a clean run completes the round.
void checkRound(RoundSpec r, Size board, String why) {
  final area = Offset.zero & board;
  final given = r.spec.initiallyPlaced.keys.toSet();
  final loose = [
    for (final p in r.spec.pieces)
      if (!given.contains(p.id)) p,
  ];
  for (final p in r.spec.pieces) {
    expect(p.size, greaterThanOrEqualTo(Piece.minPieceSize), reason: why);
    final rect = Rect.fromCenter(center: p.home, width: p.size, height: p.size);
    expect(area.contains(rect.topLeft), isTrue, reason: why);
    expect(
      area.contains(rect.bottomRight - const Offset(1, 1)),
      isTrue,
      reason: why,
    );
    // A round that ends early (completeAt) may have decoys with no target
    // (feed the monster's wrong cookies); otherwise every piece has one.
    if (r.spec.completeAt == null) {
      expect(
        r.spec.targets.where((t) => r.spec.matches(p, t)),
        isNotEmpty,
        reason: why,
      );
    }
  }
  // Pieces at rest never overlap, so a touch picks the one under the finger.
  for (var i = 0; i < loose.length; i++) {
    for (var k = i + 1; k < loose.length; k++) {
      expect(
        (loose[i].home - loose[k].home).distance,
        greaterThanOrEqualTo(Piece.minPieceSize),
        reason: why,
      );
    }
  }
  final b = DragBoard(r.spec);
  var pointer = 0;
  for (final p in loose) {
    if (b.isComplete) break;
    final t = r.spec.targets
        .where(
          (t) =>
              r.spec.matches(p, t) && b.placedIdsOn(t.id).length < t.capacity,
        )
        .firstOrNull;
    if (t == null) continue; // a decoy
    b
      ..pointerDown(++pointer, p.home)
      ..pointerMove(pointer, t.center + const Offset(0, DragBoard.liftOffset));
    expect(b.pointerUp(pointer)!.kind, DropKind.correct, reason: why);
  }
  expect(b.isComplete, isTrue, reason: why);
}
