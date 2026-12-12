import 'dart:math';
import 'dart:ui';

import 'package:smart_kids_doodle/core/games/game_data.dart';
import 'package:smart_kids_doodle/core/games/game_definition.dart';
import 'package:smart_kids_doodle/core/games/game_demo.dart';

/// One picture to choose from.
class WordChoice {
  const WordChoice({
    required this.id,
    required this.cardId,
    required this.center,
    required this.size,
  });

  final String id;

  /// The picture card shown.
  final String cardId;
  final Offset center;
  final double size;

  Rect get rect => Rect.fromCenter(center: center, width: size, height: size);
}

/// What a tap on a picture did.
enum WordTap {
  /// Nothing: the round is over or that picture was already tried.
  ignored,

  /// The picture of the word: the round is done.
  correct,

  /// Another picture: it fades and counts as a miss.
  wrong,
}

/// Word to picture (FR-CNT-01): the word is shown and spoken, and the child
/// taps its picture. Pure Dart; the host speaks and animates.
class WordPictureRound extends GameRound {
  WordPictureRound({
    required this.word,
    required this.answer,
    required this.choices,
    required this.wordRect,
    this.prompt,
    this.sequence,
    this.sound,
  });

  /// The word card being read.
  final String word;

  /// The picture card that goes with it.
  final String answer;
  final List<WordChoice> choices;

  /// Where the word is shown.
  final Rect wordRect;

  /// Spoken instead of the word, and shown as a speaker (odd one out:
  /// "Which one is different?"). The right picture then says its own name.
  final String? prompt;

  /// Shown instead of the word: cards in order with one gap (null) that
  /// the answer fills (missing letter: A _ C).
  final List<String?>? sequence;

  /// A card whose sound is the question, shown as a speaker (sound safari:
  /// the letter is heard, never shown). The host plays the card's recorded
  /// sound, or says a line with its name when there is none (ADR-059).
  final String? sound;

  /// Pictures tapped that were not the word's.
  final Set<int> tried = {};
  bool _done = false;

  bool get isComplete => _done;

  /// A press on the right picture (not made).
  @override
  GameDemo? answerDemo() {
    final i = answerIndex;
    return _done || i < 0 ? null : TapDemo(choices[i].center);
  }

  /// A tap between the first two pictures: down among them, on none.
  @override
  GameDemo neutralDemo(Size board) => choices.length < 2
      ? super.neutralDemo(board)
      : TapDemo((choices[0].center + choices[1].center) / 2);

  int get answerIndex => choices.indexWhere((c) => c.cardId == answer);

  int indexOf(String id) => choices.indexWhere((c) => c.id == id);

  WordTap tap(int i) {
    if (_done || i < 0 || i >= choices.length || tried.contains(i)) {
      return WordTap.ignored;
    }
    if (choices[i].cardId == answer) {
      _done = true;
      return WordTap.correct;
    }
    tried.add(i);
    return WordTap.wrong;
  }
}

/// Deals word-to-picture rounds. The file lists `pairs` once at the top
/// (`{"word": word card id, "picture": picture card id}`); each level gives
/// `choices` (2–4 pictures). The other pictures come from pairs of other
/// words, so none of them is also right.
///
/// Also letter to picture (`letter_picture`): the "word" is a letter card
/// and a letter has several pictures (B: bus, boat, bear). When the host
/// names the card being played (`card`, see [GameData.forCard]) and it has
/// pairs, every round asks for that card. Its last level (`lowercase`)
/// shows the small letter instead of the capital (FR-DRG-02).
class WordPictureGame extends GameDefinition {
  const WordPictureGame({this.id = 'word_picture'});

  static const gap = 16.0;

  /// Pictures never get bigger than this (dp).
  static const maxChoice = 200.0;

  @override
  final String id;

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
        (p['word'] as String, p['picture'] as String),
    ];
    // `alias` (optional) lets a card play another card's pairs: a lowercase
    // letter plays its capital's pictures, and the letter shown is its own.
    final alias = (data.extra['alias'] as Map?)?.cast<String, String>();
    final card = data.level(level)['card'];
    final key = alias?[card] ?? card;
    final mine = [
      for (final p in pairs)
        if (p.$1 == key) p,
    ];
    final from = mine.isEmpty ? pairs : mine;
    final (word, picture) = from[rng.nextInt(from.length)];
    // A level with `lowercase: true` (letter to picture's last level) shows
    // a capital's small letter, found through the alias map, so the child
    // links b to B's pictures. A letter without a small card keeps its
    // capital.
    final lowerOf = {
      if (alias != null)
        for (final e in alias.entries) e.value: e.key,
    };
    final lowercase = data.level(level)['lowercase'] == true;
    final shownWord = mine.isNotEmpty && key != card
        ? card as String
        : lowercase
        ? lowerOf[word] ?? word
        : word;
    final others = {
      for (final (w, pic) in pairs)
        if (w != word) pic,
    }.toList()..shuffle(rng);
    final count = min(data.level(level)['choices'] as int, others.length + 1);
    final shown = [picture, ...others.take(count - 1)]..shuffle(rng);

    // The word across the top third; the pictures below it.
    return WordPictureRound(
      word: shownWord,
      answer: picture,
      wordRect: Rect.fromLTWH(0, 0, board.width, board.height * 0.32),
      choices: layoutChoices(shown, board),
    );
  }

  /// Lays [cards] out as pictures below the top third of [board]: one row,
  /// or two rows of two when that gives bigger pictures.
  static List<WordChoice> layoutChoices(List<String> cards, Size board) {
    final count = cards.length;
    final top = board.height * 0.38;
    final cols = count == 4 && board.width < board.height ? 2 : count;
    final rows = (count / cols).ceil();
    final size = min(
      maxChoice,
      min(
        (board.width - gap * (cols - 1)) / cols,
        (board.height - top - gap * (rows - 1)) / rows,
      ),
    );
    final left = (board.width - (cols * size + gap * (cols - 1))) / 2;
    return [
      for (var i = 0; i < count; i++)
        WordChoice(
          id: 'p$i',
          cardId: cards[i],
          center: Offset(
            left + (i % cols) * (size + gap) + size / 2,
            top + (i ~/ cols) * (size + gap) + size / 2,
          ),
          size: size,
        ),
    ];
  }
}
