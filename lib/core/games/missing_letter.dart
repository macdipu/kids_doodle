import 'dart:math';
import 'dart:ui';

import 'package:smart_kids_doodle/core/games/game_data.dart';
import 'package:smart_kids_doodle/core/games/game_definition.dart';
import 'package:smart_kids_doodle/core/games/word_picture.dart';

/// Missing letter (FR-GAM-01): a run of letters in order with one gap
/// (A _ C); the child taps the letter that fills it. Played on the word to
/// picture board: the run is shown across the top and the choices below.
///
/// The file lists `sequence` (card ids in order, A to Z). Each level gives
/// `shown` (letters in the run, gap included) and `choices` (2–4). When the
/// host names the card being played (`card`, see [GameData.forCard]) and
/// it is in the sequence, that card is the gap; otherwise the gap is random.
///
/// Also missing number (`missing_number`, 0 to 20) with its own sequence.
class MissingLetterGame extends GameDefinition {
  const MissingLetterGame({this.id = 'missing_letter'});

  @override
  final String id;

  @override
  WordPictureRound buildRound(
    GameData data,
    int level,
    Random rng,
    Size board,
  ) {
    // One `sequence`, or several `sequences` (A–Z and a–z): the one holding
    // the played card, else a random one.
    final sequences = [
      if (data.extra['sequences'] case final Map<String, dynamic> named)
        for (final s in named.values) (s as List).cast<String>()
      else
        (data.extra['sequence'] as List).cast<String>(),
    ];
    final spec = data.level(level);
    final card = spec['card'];
    final sequence =
        sequences.where((s) => s.contains(card)).firstOrNull ??
        sequences[rng.nextInt(sequences.length)];
    final shown = min(spec['shown'] as int, sequence.length);
    final at = sequence.contains(card)
        ? sequence.indexOf(card as String)
        : rng.nextInt(sequence.length);
    // The run holds the gap; where the gap sits in it is random, but the run
    // stays inside the sequence (A is always first, Z last).
    final lowest = max(0, at - shown + 1);
    final highest = min(at, sequence.length - shown);
    final start = lowest + rng.nextInt(highest - lowest + 1);
    final run = sequence.sublist(start, start + shown);
    final answer = sequence[at];

    final others = [
      for (final s in sequence)
        if (!run.contains(s)) s,
    ]..shuffle(rng);
    final count = min(spec['choices'] as int, others.length + 1);
    final choices = [answer, ...others.take(count - 1)]..shuffle(rng);

    // The run across the top third; the choices in one row below it (two
    // rows of two when that gives bigger tiles).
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
      word: answer,
      answer: answer,
      sequence: run.map((s) => s == answer ? null : s).toList(),
      wordRect: Rect.fromLTWH(0, 0, board.width, board.height * 0.32),
      choices: [
        for (var i = 0; i < count; i++)
          WordChoice(
            id: 'p$i',
            cardId: choices[i],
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
