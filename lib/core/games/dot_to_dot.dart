import 'dart:math';
import 'dart:ui';

import 'package:smart_kids_doodle/core/games/color_sort.dart';
import 'package:smart_kids_doodle/core/games/game_data.dart';
import 'package:smart_kids_doodle/core/games/game_definition.dart';
import 'package:smart_kids_doodle/core/games/game_demo.dart';

/// What a touch on the dot board did.
enum DotTap {
  /// Nothing near a dot, or the picture is done.
  ignored,

  /// The next dot: a line joins it.
  correct,

  /// Another dot: it shakes and counts as a miss.
  wrong,
}

/// Dot-to-dot (FR-GAM-01): numbered dots around a shape; the child touches
/// them in order (1, 2, 3...) and a line joins each to the last; the last
/// closes the shape and it fills with colour. Pure Dart; the host speaks
/// and paints.
class DotToDotRound extends GameRound {
  DotToDotRound({
    required this.name,
    required this.color,
    required this.dots,
    required this.guided,
    required this.reach,
  });

  /// The shape's name (said when it is finished).
  final String name;
  final Color color;

  /// Dot centres in order; dot k is numbered k + 1.
  final List<Offset> dots;

  /// The next dot is ringed (the easiest level).
  final bool guided;

  /// How far from a dot a touch still counts (dp).
  final double reach;

  /// The middle of the dots (numbers are written away from it).
  Offset get centre {
    var x = 0.0;
    var y = 0.0;
    for (final d in dots) {
      x += d.dx;
      y += d.dy;
    }
    return Offset(x / dots.length, y / dots.length);
  }

  /// Dots joined so far.
  int joined = 0;

  bool get isComplete => joined == dots.length;

  /// A tap on the next dot (its number is on the board already).
  @override
  GameDemo? answerDemo() => isComplete ? null : TapDemo(dots[joined]);

  /// The dot to touch next, or -1 when done.
  int get next => isComplete ? -1 : joined;

  /// The dot a touch at [p] means: the next one if it is within reach
  /// (so a crowded board never punishes a near miss), else the nearest
  /// other within reach, else -1.
  int dotAt(Offset p) {
    if (isComplete) return -1;
    if ((dots[joined] - p).distance <= reach) return joined;
    var best = -1;
    var bestD = reach;
    for (var i = 0; i < dots.length; i++) {
      final d = (dots[i] - p).distance;
      if (d <= bestD) {
        best = i;
        bestD = d;
      }
    }
    return best;
  }

  DotTap tap(int i) {
    if (isComplete || i < 0 || i >= dots.length) return DotTap.ignored;
    if (i < joined) return DotTap.ignored; // already joined: no penalty
    if (i != joined) return DotTap.wrong;
    joined++;
    return DotTap.correct;
  }
}

/// Deals dot-to-dot rounds. The file lists `pictures` once at the top
/// (`{"name", "rgb", "points": [[x, y], ...]}` with x and y as fractions
/// of a square, in drawing order); each level names its `pictures` and
/// whether it is `guided` (the next dot is ringed).
class DotToDotGame extends GameDefinition {
  const DotToDotGame();

  /// Spoken at the start of a round.
  static const prompt = 'Join the dots!';

  /// A touch this far from a dot still counts (dp).
  static const reach = 40.0;

  @override
  String get id => 'dot_to_dot';

  @override
  DotToDotRound buildRound(GameData data, int level, Random rng, Size board) {
    final all = {
      for (final p
          in (data.extra['pictures'] as List).cast<Map<String, dynamic>>())
        p['name'] as String: p,
    };
    final spec = data.level(level);
    final names = (spec['pictures'] as List).cast<String>();
    final picture = all[names[rng.nextInt(names.length)]]!;
    // The shape in the biggest square that fits, keeping a margin for the
    // dots' numbers.
    const margin = 36.0;
    final side = min(board.width, board.height) - margin * 2;
    final left = (board.width - side) / 2;
    final top = (board.height - side) / 2;
    return DotToDotRound(
      name: picture['name'] as String,
      color: ColorSortGame.parseRgb(picture['rgb'] as String),
      guided: spec['guided'] == true,
      reach: reach,
      dots: [
        for (final p in (picture['points'] as List).cast<List<dynamic>>())
          Offset(left + (p[0] as num) * side, top + (p[1] as num) * side),
      ],
    );
  }
}
