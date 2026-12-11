import 'dart:math';
import 'dart:ui';

import 'package:smart_kids_doodle/core/drag_game/drag_models.dart';
import 'package:smart_kids_doodle/core/games/color_sort.dart';
import 'package:smart_kids_doodle/core/games/game_data.dart';
import 'package:smart_kids_doodle/core/games/game_definition.dart';

/// Shape sorter (docs/GAMES.md): drop each shape into the hole of the same
/// shape. Level 1 has 3 shapes, level 2 has 6, level 3 turns the holes.
///
/// A level with `colors` (`[{"name": "red", "rgb": "#E53935"}, ...]`) is a
/// colour level (ADR-061): every shape comes in every colour, each hole is
/// rimmed in one colour, and a piece fits only the hole of its shape and
/// colour. The payload, which is also what is said on a right drop, is then
/// "red circle".
class ShapeSorterGame extends DragGameDefinition {
  const ShapeSorterGame();

  @override
  String get id => 'shape_sorter';

  /// The shapes and, on a colour level, their colours, as
  /// `(payload, shape, colour)`; colour is null on the plain levels.
  static List<(String, String, Color?)> items(Map<String, dynamic> cfg) {
    final shapes = (cfg['shapes'] as List).cast<String>();
    final colors = [
      for (final c in (cfg['colors'] as List?) ?? const [])
        (
          name: (c as Map)['name'] as String,
          color: ColorSortGame.parseRgb(c['rgb'] as String),
        ),
    ];
    if (colors.isEmpty) return [for (final s in shapes) (s, s, null)];
    return [
      for (final c in colors)
        for (final s in shapes) ('${c.name} $s', s, c.color),
    ];
  }

  @override
  RoundSpec buildRound(GameData data, int level, Random rng, Size board) {
    final cfg = data.level(level);
    final all = items(cfg);
    final rotated = cfg['rotatedHoles'] == true;
    final n = all.length;

    // Pieces are at least 72 dp; shrink holes' spacing before pieces.
    final size = max(Piece.minPieceSize, min<double>(96, board.width / 4.2));
    final holeSize = size + 16;
    final targetCentres = layoutGrid(
      count: n,
      width: board.width,
      top: 0,
      bottom: board.height * 0.48,
      itemSize: holeSize,
    );
    final pieceCentres = layoutGrid(
      count: n,
      width: board.width,
      top: board.height * 0.56,
      bottom: board.height,
      itemSize: size,
    );

    final holeOrder = [...all]..shuffle(rng);
    final pieceOrder = [...all]..shuffle(rng);
    String key(String payload) => payload.replaceAll(' ', '_');

    final rotations = <String, double>{};
    final targets = <Target>[
      for (var i = 0; i < n; i++)
        Target(
          id: 'hole_${key(holeOrder[i].$1)}',
          center: targetCentres[i],
          size: holeSize,
          payload: holeOrder[i].$1,
        ),
    ];
    if (rotated) {
      for (final t in targets) {
        rotations[t.id] = (rng.nextInt(7) + 1) * pi / 4; // 45°–315°
      }
    }
    final pieces = <Piece>[
      for (var i = 0; i < n; i++)
        Piece(
          id: 'piece_${key(pieceOrder[i].$1)}',
          home: pieceCentres[i],
          size: size,
          payload: pieceOrder[i].$1,
        ),
    ];
    // Plain levels draw each shape in its own colour from its payload; a
    // colour level says how every item looks.
    final looks = <String, ItemLook>{
      for (final (i, (_, shape, color)) in holeOrder.indexed)
        if (color != null)
          targets[i].id: ItemLook(
            shape: shape,
            color: color,
            style: LookStyle.rim,
          ),
      for (final (i, (_, shape, color)) in pieceOrder.indexed)
        if (color != null) pieces[i].id: ItemLook(shape: shape, color: color),
    };
    return RoundSpec(
      spec: DragGameSpec(
        pieces: pieces,
        targets: targets,
        matches: (p, t) => p.payload == t.payload,
      ),
      targetRotations: rotations,
      looks: looks,
    );
  }
}
