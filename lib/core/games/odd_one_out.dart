import 'dart:math';
import 'dart:ui';

import 'package:smart_kids_doodle/core/games/game_data.dart';
import 'package:smart_kids_doodle/core/games/game_definition.dart';
import 'package:smart_kids_doodle/core/games/word_picture.dart';

/// Odd one out (FR-GAM-01): pictures of one group and one picture of
/// another; the child taps the one that does not belong. Played on the word
/// to picture board, with a spoken question instead of a word.
///
/// The file lists `groups` (group name to picture card ids) and `near`
/// (pairs of groups that are easy to mix up, such as fruits and
/// vegetables). Each level gives `choices` (3–4 pictures) and may set
/// `near: true` to take the odd picture from a near group. When the host
/// names the card being played (`card`, see [GameData.forCard]) and it is
/// in a group, the round's group is that card's group and the card is
/// among the pictures that belong.
class OddOneOutGame extends GameDefinition {
  const OddOneOutGame();

  /// Spoken at the start of a round and on a tap of the speaker.
  static const question = 'Which one is different?';

  @override
  String get id => 'odd_one_out';

  @override
  WordPictureRound buildRound(
    GameData data,
    int level,
    Random rng,
    Size board,
  ) {
    final groups = {
      for (final e in (data.extra['groups'] as Map).entries)
        e.key as String: (e.value as List).cast<String>(),
    };
    final near = [
      for (final p in (data.extra['near'] as List? ?? const []))
        (p as List).cast<String>(),
    ];
    final spec = data.level(level);
    final count = spec['choices'] as int;
    final card = spec['card'];

    final names = groups.keys.toList()..sort();
    final mine = names.where((g) => groups[g]!.contains(card)).firstOrNull;
    final usable = names.where((g) => groups[g]!.length >= count - 1).toList();
    final group = mine ?? usable[rng.nextInt(usable.length)];

    // The odd picture's group: a near one on hard levels when there is one.
    final others = names.where((g) => g != group).toList();
    final close = [
      for (final p in near)
        if (p.contains(group))
          for (final g in p)
            if (g != group && groups.containsKey(g)) g,
    ];
    final from = spec['near'] == true && close.isNotEmpty ? close : others;
    final oddGroup = from[rng.nextInt(from.length)];
    final odd = groups[oddGroup]![rng.nextInt(groups[oddGroup]!.length)];

    final same = [...groups[group]!]..shuffle(rng);
    if (card is String && same.remove(card)) same.insert(0, card);
    final shown = [odd, ...same.take(count - 1)]..shuffle(rng);

    // A speaker across the top; the pictures in one row below it (two rows
    // of two when that gives bigger pictures).
    final top = board.height * 0.38;
    final cols = count == 4 && board.width < board.height ? 2 : count;
    final rows = (count / cols).ceil();
    const gap = WordPictureGame.gap;
    final size = min(
      WordPictureGame.maxChoice,
      min(
        (board.width - gap * (cols - 1)) / cols,
        (board.height - top - gap * (rows - 1)) / rows,
      ),
    );
    final left = (board.width - (cols * size + gap * (cols - 1))) / 2;
    return WordPictureRound(
      word: odd,
      answer: odd,
      prompt: question,
      wordRect: Rect.fromLTWH(0, 0, board.width, board.height * 0.32),
      choices: [
        for (var i = 0; i < shown.length; i++)
          WordChoice(
            id: 'p$i',
            cardId: shown[i],
            center: Offset(
              left + (i % cols) * (size + gap) + size / 2,
              top + (i ~/ cols) * (size + gap) + size / 2,
            ),
            size: size,
          ),
      ],
    );
  }
}
