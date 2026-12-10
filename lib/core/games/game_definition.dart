import 'dart:math';
import 'dart:ui';

import 'package:smart_kids_doodle/core/drag_game/drag_models.dart';
import 'package:smart_kids_doodle/core/games/game_data.dart';

/// One round of a drag game, laid out for a board of a given size.
class RoundSpec {
  const RoundSpec({required this.spec, this.targetRotations = const {}});

  final DragGameSpec spec;

  /// Radians to draw a target rotated (shape sorter level 3), by target id.
  final Map<String, double> targetRotations;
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
