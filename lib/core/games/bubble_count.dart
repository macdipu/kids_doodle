import 'dart:math';
import 'dart:ui';

import 'package:smart_kids_doodle/core/games/game_data.dart';
import 'package:smart_kids_doodle/core/games/game_definition.dart';
import 'package:smart_kids_doodle/core/games/game_demo.dart';
import 'package:smart_kids_doodle/core/games/word_picture.dart';

/// What a tap on a bubble did.
enum BubbleTap {
  /// Nothing: popped already, or counting is over.
  ignored,

  /// It popped; [BubbleCountRound.count] went up by one.
  popped,
}

/// Bubble count (FR-GAM-01): bubbles float on the board; the child pops
/// them one by one (each pop says the count so far), then taps how many
/// there were among two or three numbers. Pure Dart; the host speaks and
/// animates.
class BubbleCountRound extends GameRound {
  BubbleCountRound({
    required this.answer,
    required this.bubbles,
    required this.size,
    required this.choices,
    required this.numbers,
  });

  /// The number card for how many bubbles there are.
  final String answer;

  /// Bubble centres.
  final List<Offset> bubbles;

  /// Bubble diameter (dp).
  final double size;

  /// Number cards to choose from, shown once every bubble has popped.
  final List<WordChoice> choices;

  /// Number cards in order (index = value), to say the count.
  final List<String> numbers;

  final Set<int> popped = {};

  /// Choices tapped that were not the answer.
  final Set<int> tried = {};
  bool _done = false;

  /// Bubbles popped so far.
  int get count => popped.length;

  /// Every bubble has popped: the numbers can be chosen.
  bool get counted => popped.length == bubbles.length;
  bool get isComplete => _done;

  /// A tap on the first bubble still up; once all have popped there is no
  /// move to show that does not give the count away.
  @override
  GameDemo? answerDemo() {
    for (var i = 0; i < bubbles.length; i++) {
      if (!popped.contains(i)) return TapDemo(bubbles[i]);
    }
    return null;
  }

  /// While counting, a tap between the first two numbers; before, the
  /// first bubble.
  @override
  GameDemo neutralDemo(Size board) {
    if (!counted || choices.length < 2) {
      return answerDemo() ?? super.neutralDemo(board);
    }
    return TapDemo((choices[0].center + choices[1].center) / 2);
  }

  int get answerIndex => choices.indexWhere((c) => c.cardId == answer);

  /// The number card for [count] (said after each pop).
  String get countCard => numbers[count];

  Rect bubbleRect(int i) =>
      Rect.fromCenter(center: bubbles[i], width: size, height: size);

  BubbleTap tapBubble(int i) {
    if (counted || i < 0 || i >= bubbles.length || popped.contains(i)) {
      return BubbleTap.ignored;
    }
    popped.add(i);
    return BubbleTap.popped;
  }

  WordTap tapChoice(int i) {
    if (!counted ||
        _done ||
        i < 0 ||
        i >= choices.length ||
        tried.contains(i)) {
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

/// Deals bubble count rounds. The file lists `numbers` (number card ids in
/// order, index = value). Each level gives `min` and `max` (how many
/// bubbles, 1–10) and `choices` (2–3). When the host names the card being
/// played (`card`, see [GameData.forCard]) and it is a number from 1 to
/// 10, that many bubbles are shown.
class BubbleCountGame extends GameDefinition {
  const BubbleCountGame();

  /// Spoken at the start of a round.
  static const popPrompt = 'Pop the bubbles!';

  /// Spoken when every bubble has popped.
  static const countPrompt = 'How many?';

  static const maxBubbles = 10;
  static const gap = 16.0;

  @override
  String get id => 'bubble_count';

  @override
  BubbleCountRound buildRound(
    GameData data,
    int level,
    Random rng,
    Size board,
  ) {
    final numbers = (data.extra['numbers'] as List).cast<String>();
    final spec = data.level(level);
    final lo = spec['min'] as int;
    final hi = min(spec['max'] as int, maxBubbles);
    final fromCard = numbers.indexOf(spec['card'] as String? ?? '');
    final n = fromCard >= 1 && fromCard <= maxBubbles
        ? fromCard
        : lo + rng.nextInt(hi - lo + 1);

    // Choices: the answer and its neighbours (never below 1).
    final want = spec['choices'] as int;
    final near = [
      for (final d in [1, -1, 2, -2, 3])
        if (n + d >= 1 && n + d < numbers.length) n + d,
    ];
    final values = [n, ...near.take(want - 1)]..shuffle(rng);

    // The numbers along the bottom; the bubbles in a grid above, each
    // nudged a little so they do not look lined up.
    final choiceSize = min<double>(
      140,
      min(
        (board.width - gap * (values.length - 1)) / values.length,
        board.height * 0.24,
      ),
    );
    final choiceTop = board.height - choiceSize;
    final choiceLeft =
        (board.width -
            (values.length * choiceSize + gap * (values.length - 1))) /
        2;
    final area = Size(board.width, choiceTop - gap);
    var cols = 1;
    while (cols < n && (n / cols).ceil() * area.width > cols * area.height) {
      cols++;
    }
    final rows = (n / cols).ceil();
    final cell = min(area.width / cols, area.height / rows);
    final size = min<double>(150, cell * 0.8);
    final left = (area.width - cols * cell) / 2;
    final top = (area.height - rows * cell) / 2;
    final slack = (cell - size) / 2;
    final cells = [for (var i = 0; i < cols * rows; i++) i]..shuffle(rng);
    return BubbleCountRound(
      answer: numbers[n],
      numbers: numbers,
      size: size,
      bubbles: [
        for (final c in cells.take(n))
          Offset(
            left + (c % cols + 0.5) * cell + (rng.nextDouble() * 2 - 1) * slack,
            top + (c ~/ cols + 0.5) * cell + (rng.nextDouble() * 2 - 1) * slack,
          ),
      ],
      choices: [
        for (var i = 0; i < values.length; i++)
          WordChoice(
            id: 'n$i',
            cardId: numbers[values[i]],
            center: Offset(
              choiceLeft + i * (choiceSize + gap) + choiceSize / 2,
              choiceTop + choiceSize / 2,
            ),
            size: choiceSize,
          ),
      ],
    );
  }
}
