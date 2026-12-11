import 'dart:math';
import 'dart:ui';

import 'package:smart_kids_doodle/core/drag_game/drag_models.dart';
import 'package:smart_kids_doodle/core/games/game_data.dart';
import 'package:smart_kids_doodle/core/games/game_definition.dart';

/// Shape sorter (docs/GAMES.md): drop each shape into the hole of the same
/// shape. Level 1 has 3 shapes, level 2 has 6, level 3 turns the holes.
class ShapeSorterGame extends DragGameDefinition {
  const ShapeSorterGame();

  @override
  String get id => 'shape_sorter';

  @override
  RoundSpec buildRound(GameData data, int level, Random rng, Size board) {
    final cfg = data.level(level);
    final shapes = (cfg['shapes'] as List).cast<String>().toList();
    final rotated = cfg['rotatedHoles'] == true;
    final n = shapes.length;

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

    final holeOrder = [...shapes]..shuffle(rng);
    final pieceOrder = [...shapes]..shuffle(rng);

    final rotations = <String, double>{};
    final targets = <Target>[
      for (var i = 0; i < n; i++)
        Target(
          id: 'hole_${holeOrder[i]}',
          center: targetCentres[i],
          size: holeSize,
          payload: holeOrder[i],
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
          id: 'piece_${pieceOrder[i]}',
          home: pieceCentres[i],
          size: size,
          payload: pieceOrder[i],
        ),
    ];
    return RoundSpec(
      spec: DragGameSpec(
        pieces: pieces,
        targets: targets,
        matches: (p, t) => p.payload == t.payload,
      ),
      targetRotations: rotations,
    );
  }
}
