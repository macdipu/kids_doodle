import 'dart:math';
import 'dart:ui';

import 'package:smart_kids_doodle/core/games/game_data.dart';
import 'package:smart_kids_doodle/core/games/game_definition.dart';
import 'package:smart_kids_doodle/core/games/word_picture.dart';

/// Sound safari (FR-GAM-01, ADR-059): the child hears a letter's sound,
/// never sees the letter, and taps the animal whose name starts with it.
/// Played on the word to picture board with a speaker instead of a word.
///
/// The file lists `pairs` once at the top (`{"letter", "picture", "group"}`:
/// a letter card, an animal or bird picture card whose name starts with
/// it, and the picture's group) and may give an `alias` map (a small letter
/// plays its capital's pairs, ADR-044). Each level gives `choices` (2–4
/// pictures) and `groups` (the picture groups it deals from). When the
/// host names the card being played (`card`, see [GameData.forCard]) and
/// it has pairs, every round asks for that card; if none of its pictures
/// is in the level's groups (O has only an owl), its own pictures are used
/// anyway. The other pictures always belong to other letters.
class SoundSafariGame extends GameDefinition {
  const SoundSafariGame();

  /// Phrasebook key of the question said when the letter has no recorded
  /// sound (`{letter}` is its name): text-to-speech cannot say a phonic.
  static const question = 'prompt.sound_safari';

  /// Phrasebook key said after the right tap (`{letter}`, `{word}`).
  static const found = 'prompt.sound_safari_found';

  @override
  String get id => 'sound_safari';

  @override
  WordPictureRound buildRound(
    GameData data,
    int level,
    Random rng,
    Size board,
  ) {
    final pairs = [
      for (final p
          in (data.extra['pairs'] as List).cast<Map<String, dynamic>>())
        (
          letter: p['letter'] as String,
          picture: p['picture'] as String,
          group: p['group'] as String?,
        ),
    ];
    final spec = data.level(level);
    final groups = (spec['groups'] as List?)?.cast<String>();
    bool inLevel(({String letter, String picture, String? group}) p) =>
        groups == null || groups.contains(p.group);

    final alias = (data.extra['alias'] as Map?)?.cast<String, String>();
    final card = spec['card'];
    final key = alias?[card] ?? card;
    final mine = [
      for (final p in pairs)
        if (p.letter == key) p,
    ];
    final open = pairs.where(inLevel).toList();
    final mineOpen = mine.where(inLevel).toList();
    final from = mineOpen.isNotEmpty
        ? mineOpen
        : mine.isNotEmpty
        ? mine
        : open;
    final answer = from[rng.nextInt(from.length)];
    // Played from a small letter, the sound is that card's own.
    final sound = mine.isNotEmpty ? card as String : answer.letter;

    final others = {
      for (final p in open)
        if (p.letter != answer.letter) p.picture,
    }.toList()..shuffle(rng);
    final count = min(spec['choices'] as int, others.length + 1);
    final shown = [answer.picture, ...others.take(count - 1)]..shuffle(rng);

    return WordPictureRound(
      // The right picture says its own name.
      word: answer.picture,
      answer: answer.picture,
      sound: sound,
      wordRect: Rect.fromLTWH(0, 0, board.width, board.height * 0.32),
      choices: WordPictureGame.layoutChoices(shown, board),
    );
  }
}
