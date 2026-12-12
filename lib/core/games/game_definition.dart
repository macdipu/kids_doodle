import 'dart:math';
import 'dart:ui';

import 'package:smart_kids_doodle/core/drag_game/drag_board.dart';
import 'package:smart_kids_doodle/core/drag_game/drag_models.dart';
import 'package:smart_kids_doodle/core/games/game_data.dart';
import 'package:smart_kids_doodle/core/games/game_demo.dart';

/// How an item is drawn.
enum LookStyle {
  /// A coloured shape (the default for pieces).
  piece,

  /// A light, outlined hole (the default for targets).
  hole,

  /// A dark filled outline (shadow match).
  silhouette,

  /// A hole rimmed and lightly tinted in the look's colour, so only the
  /// piece of that shape and colour fits (shape sorter's colour level).
  rim,

  /// A bucket in a colour that takes several pieces (color sort).
  bucket,

  /// A mouth that eats what is dropped on it: placed pieces are not drawn
  /// (feed the monster).
  mouth,
}

/// What a piece or target looks like. Games without images describe their
/// items this way and `features/game_host` paints them.
class ItemLook {
  const ItemLook({
    required this.shape,
    this.color,
    this.style,
    this.scale = 1,
    this.label,
    this.picture,
  });

  /// A name `shapePath` knows (circle, star, bucket, ...).
  final String shape;

  /// Fill colour; null uses the shape's default colour.
  final Color? color;

  /// Null means [LookStyle.piece] for pieces and [LookStyle.hole] for
  /// targets.
  final LookStyle? style;

  /// Drawn size as a fraction of the item's size. A piece keeps its full
  /// touch area (size order draws small pieces inside large ones).
  final double scale;

  /// A numeral drawn on the item (number train). Children's screens show
  /// no words; numerals are content, like letters.
  final String? label;

  /// A picture card id drawn on a white disc instead of a coloured shape
  /// (picture sort). Missing art falls back to the plain shape.
  final String? picture;
}

/// Something drawn on the board that cannot be dragged or dropped on: the
/// engine and the cars already filled in on the number train.
class BoardDecoration {
  const BoardDecoration({
    required this.center,
    required this.size,
    required this.look,
  });

  final Offset center;
  final double size;
  final ItemLook look;
}

/// One round of any game, laid out for a board of a given size: a drag
/// round ([RoundSpec]) or a tap game's own round (memory cards).
abstract class GameRound {
  const GameRound();

  /// The right move as it stands now, for the demo hand to start but not
  /// finish (ADR-070); null when no move fits or the round moves too much
  /// to point at (balloons fly). A drag round's demo comes from its
  /// [DragBoard] instead.
  GameDemo? answerDemo() => null;

  /// A demo that shows the gesture without giving the answer away. By
  /// default a tap in the middle of the board.
  GameDemo neutralDemo(Size board) => TapDemo(board.center(Offset.zero));
}

/// One round of a drag game, laid out for a board of a given size.
class RoundSpec extends GameRound {
  const RoundSpec({
    required this.spec,
    this.targetRotations = const {},
    this.looks = const {},
    this.decorations = const [],
    this.prompt,
    this.sayOnCorrect,
  });

  /// Spoken when the round starts (count and drop says the number to reach).
  final String? prompt;

  /// What to say after a correct drop, given the board after the drop. Null
  /// says the piece's payload when it is a string (a shape or colour name).
  final String? Function(DragBoard board, Piece piece)? sayOnCorrect;

  /// Drawn above the targets and below the pieces.
  final List<BoardDecoration> decorations;

  final DragGameSpec spec;

  /// Radians to draw a target rotated (shape sorter level 3), by target id.
  final Map<String, double> targetRotations;

  /// Looks by piece or target id. An item without one is drawn as the shape
  /// its payload names, pieces in colour and targets as holes (shape sorter).
  final Map<String, ItemLook> looks;
}

/// A game plugs into `GameHost` by implementing this (docs/GAMES.md). Drag
/// games return a [RoundSpec]; tap games return their own [GameRound].
/// Pure Dart: the widgets that paint a round live in `features/game_host`.
abstract class GameDefinition {
  const GameDefinition();

  String get id;

  /// How the demo hand shows this game when its file does not say
  /// (`"demo"` in `games/<id>.json`, ADR-070).
  DemoStyle get demo => DemoStyle.answer;

  /// Builds a round for [level] (1-based) on a board of [board] dp.
  GameRound buildRound(GameData data, int level, Random rng, Size board);
}

/// A drag game: its rounds are [RoundSpec]s played on the drag board.
abstract class DragGameDefinition extends GameDefinition {
  const DragGameDefinition();

  @override
  RoundSpec buildRound(GameData data, int level, Random rng, Size board);
}

/// Lays [count] items in centred rows of at most as many columns as fit in
/// [width], inside the vertical band [top]..[bottom]. Returns centres.
List<Offset> layoutGrid({
  required int count,
  required double width,
  required double top,
  required double bottom,
  required double itemSize,
  double gap = 16,
}) {
  final cols = max(1, min(count, ((width + gap) / (itemSize + gap)).floor()));
  final rows = (count / cols).ceil();
  final cellH = (bottom - top) / rows;
  final out = <Offset>[];
  for (var i = 0; i < count; i++) {
    final row = i ~/ cols;
    final inRow = row == rows - 1 ? count - row * cols : cols;
    final col = i % cols;
    final rowWidth = inRow * itemSize + (inRow - 1) * gap;
    final left = (width - rowWidth) / 2;
    out.add(
      Offset(
        left + itemSize / 2 + col * (itemSize + gap),
        top + cellH * row + cellH / 2,
      ),
    );
  }
  return out;
}
