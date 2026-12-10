import 'dart:math';
import 'dart:ui';

import 'package:smart_kids_doodle/core/drag_game/drag_models.dart';
import 'package:smart_kids_doodle/core/games/game_data.dart';

/// How an item is drawn.
enum LookStyle {
  /// A coloured shape (the default for pieces).
  piece,

  /// A light, outlined hole (the default for targets).
  hole,

  /// A dark filled outline (shadow match).
  silhouette,

  /// A bucket in a colour that takes several pieces (color sort).
  bucket,
}

/// What a piece or target looks like. Games without images describe their
/// items this way and `features/game_host` paints them.
class ItemLook {
  const ItemLook({required this.shape, this.color, this.style});

  /// A name `shapePath` knows (circle, star, bucket, ...).
  final String shape;

  /// Fill colour; null uses the shape's default colour.
  final Color? color;

  /// Null means [LookStyle.piece] for pieces and [LookStyle.hole] for
  /// targets.
  final LookStyle? style;
}

/// One round of a drag game, laid out for a board of a given size.
class RoundSpec {
  const RoundSpec({
    required this.spec,
    this.targetRotations = const {},
    this.looks = const {},
  });

  final DragGameSpec spec;

  /// Radians to draw a target rotated (shape sorter level 3), by target id.
  final Map<String, double> targetRotations;

  /// Looks by piece or target id. An item without one is drawn as the shape
  /// its payload names, pieces in colour and targets as holes (shape sorter).
  final Map<String, ItemLook> looks;
}

/// A drag game plugs into `GameHost` by implementing this (docs/GAMES.md).
/// Pure Dart: the widgets that paint a round live in `features/games`.
abstract class GameDefinition {
  const GameDefinition();

  String get id;

  /// Builds a round for [level] (1-based) on a board of [board] dp.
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
