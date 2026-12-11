import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_kids_doodle/core/games/game_data.dart';
import 'package:smart_kids_doodle/core/games/memory_cards.dart';

GameData shipped() => GameData.fromJson(
  jsonDecode(
    File('assets/packs/script_latin/games/memory_cards.json')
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
  test('every level deals pairs that fit every board, cards ≥ 72 dp', () {
    final data = shipped();
    for (final board in boards) {
      for (var level = 1; level <= data.maxLevel; level++) {
        for (var seed = 0; seed < 5; seed++) {
          final r = const MemoryCardsGame().buildRound(
            data,
            level,
            Random(seed),
            board,
          );
          final pairs = data.level(level)['pairs'] as int;
          expect(r.cards, hasLength(pairs * 2));
          final counts = <String, int>{};
          for (final c in r.cards) {
            counts[c.face] = (counts[c.face] ?? 0) + 1;
            expect(c.size, greaterThanOrEqualTo(72), reason: '$board');
            expect((Offset.zero & board).contains(c.rect.topLeft), isTrue);
            expect(
              (Offset.zero & board).inflate(0.01).contains(c.rect.bottomRight),
              isTrue,
            );
          }
          expect(counts.values.every((n) => n == 2), isTrue);
          // No two cards overlap.
          for (var i = 0; i < r.cards.length; i++) {
            for (var j = i + 1; j < r.cards.length; j++) {
              expect(r.cards[i].rect.overlaps(r.cards[j].rect), isFalse);
            }
          }
        }
      }
    }
  });

  group('turning cards', () {
    MemoryRound round() => MemoryRound([
      for (final (i, f) in ['star', 'heart', 'star', 'heart'].indexed)
        MemoryCard(id: 'c$i', face: f, center: Offset(i * 100.0, 0), size: 80),
    ]);

    test('a match stays up; a mismatch turns back', () {
      final r = round();
      expect(r.tap(0), MemoryTap.flipped);
      expect(r.tap(0), MemoryTap.ignored); // already up
      expect(r.tap(1), MemoryTap.mismatch);
      expect(r.open, [0, 1]);
      r.closeMismatch();
      expect(r.isFaceUp(0), isFalse);
      expect(r.tap(0), MemoryTap.flipped);
      expect(r.tap(2), MemoryTap.match);
      expect(r.matched, {0, 2});
      expect(r.tap(2), MemoryTap.ignored);
      expect(r.isComplete, isFalse);
      expect(r.tap(1), MemoryTap.flipped);
      expect(r.tap(3), MemoryTap.match);
      expect(r.isComplete, isTrue);
    });

    test('tapping a third card turns a mismatch back at once', () {
      final r = round()
        ..tap(0)
        ..tap(1);
      expect(r.tap(2), MemoryTap.flipped);
      expect(r.open, [2]);
      expect(r.isFaceUp(0), isFalse);
    });

    test('partners', () {
      final r = round();
      expect(r.partnerOf(0), 2);
      expect(r.partnerOf(3), 1);
      expect(r.indexOf('c3'), 3);
    });
  });

  test("picture memory deals only the card group's pictures", () {
    final data = GameData.fromJson(
      jsonDecode(
        File('assets/packs/nature/games/picture_memory.json')
            .readAsStringSync(),
      ) as Map<String, dynamic>,
    );
    const game = MemoryCardsGame(id: 'picture_memory');
    expect(game.id, 'picture_memory');
    for (final group in [
      'animals',
      'birds',
      'fruits',
      'vegetables',
      'vehicles',
      'things',
    ]) {
      final forGroup = data.forGroup(group);
      for (var level = 1; level <= data.maxLevel; level++) {
        final r = game.buildRound(
          forGroup,
          level,
          Random(level),
          const Size(900, 700),
        );
        final pairs = data.level(level)['pairs'] as int;
        expect(r.cards, hasLength(pairs * 2));
        for (final c in r.cards) {
          expect(c.face, startsWith('${group}_'));
          expect(c.isShape, isFalse);
        }
      }
    }
    // A game without `byGroup` is used as it is.
    final letters = shipped();
    expect(identical(letters.forGroup('animals'), letters), isTrue);
  });

  test('colour memory deals pairs of colour cards', () {
    final data = GameData.fromJson(
      jsonDecode(
        File('assets/packs/script_latin/games/color_memory.json')
            .readAsStringSync(),
      ) as Map<String, dynamic>,
    ).forGroup('colors').forCard('colors_red');
    const game = MemoryCardsGame(id: 'color_memory');
    for (var level = 1; level <= data.maxLevel; level++) {
      final r = game.buildRound(
        data,
        level,
        Random(level),
        const Size(400, 600),
      );
      final pairs = data.level(level)['pairs'] as int;
      expect(r.cards, hasLength(pairs * 2));
      for (final c in r.cards) {
        expect(c.face, startsWith('colors_'));
        expect(c.isShape, isFalse);
        expect(c.size, greaterThanOrEqualTo(64));
      }
    }
  });
}
