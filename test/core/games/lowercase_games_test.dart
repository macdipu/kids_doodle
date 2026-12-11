import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_kids_doodle/core/games/balloon_pop.dart';
import 'package:smart_kids_doodle/core/games/feed_monster.dart';
import 'package:smart_kids_doodle/core/games/game_data.dart';
import 'package:smart_kids_doodle/core/games/word_picture.dart';

GameData shipped(String path) => GameData.fromJson(
  jsonDecode(File('assets/packs/$path.json').readAsStringSync())
      as Map<String, dynamic>,
);

const board = Size(400, 700);

/// Played from a lowercase card, the letter games deal small letters
/// (ADR-044).
void main() {
  test('letter to picture from b: b is shown, a B picture is the answer and '
      'no other B picture is offered', () {
    final data = shipped('nature/games/letter_picture');
    final pairs = [
      for (final p
          in (data.extra['pairs'] as List).cast<Map<String, dynamic>>())
        (p['word'] as String, p['picture'] as String),
    ];
    final bPictures = {
      for (final (w, pic) in pairs)
        if (w == 'latin_B') pic,
    };
    const game = WordPictureGame(id: 'letter_picture');
    for (var seed = 0; seed < 20; seed++) {
      final r = game.buildRound(
        data.forCard('latin_lower_b'),
        3,
        Random(seed),
        board,
      );
      expect(r.word, 'latin_lower_b');
      expect(bPictures, contains(r.answer));
      final wrong = [
        for (final c in r.choices)
          if (c.cardId != r.answer) c.cardId,
      ];
      expect(wrong.where(bPictures.contains), isEmpty);
    }
  });

  test('balloon pop from g: g is called among small letters', () {
    final data = shipped('script_latin/games/balloon_pop');
    const game = BalloonPopGame();
    for (var seed = 0; seed < 10; seed++) {
      final r = game.buildRound(
        data.forCard('latin_lower_g'),
        2,
        Random(seed),
        board,
      );
      expect(r.target, 'latin_lower_g');
      for (final b in r.balloons) {
        expect(b.cardId, startsWith('latin_lower_'));
      }
    }
  });

  test('feed the monster from q: q on the bib and small letters on the '
      'cookies', () {
    final data = shipped('script_latin/games/feed_monster');
    const game = FeedMonsterGame();
    final r = game.buildRound(
      data.forCard('latin_lower_q'),
      3,
      Random(1),
      board,
    );
    expect(r.prompt, 'q');
    for (final p in r.spec.pieces) {
      expect(r.looks[p.id]!.label, matches(RegExp(r'^[a-z]$')));
    }
  });
}
