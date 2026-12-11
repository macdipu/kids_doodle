import 'dart:math';
import 'dart:ui';

import 'package:smart_kids_doodle/core/drag_game/drag_models.dart';
import 'package:smart_kids_doodle/core/games/game_data.dart';
import 'package:smart_kids_doodle/core/games/game_definition.dart';

/// Size order (docs/GAMES.md): one shape in several sizes; drop each into
/// the outline of its size, which run from small (left) to big (right).
/// Level 1 has 3 sizes, then 4, then 5 (`games/size_order.json`: `count`,
/// `shapes`, `minScale`).
class SizeOrderGame extends DragGameDefinition {
  const SizeOrderGame();

  @override
  String get id => 'size_order';

  @override
  RoundSpec buildRound(GameData data, int level, Random rng, Size board) {
    final cfg = data.level(level);
    final n = cfg['count'] as int;
    final shapes = (cfg['shapes'] as List).cast<String>();
    final shape = shapes[rng.nextInt(shapes.length)];
    final minScale = (cfg['minScale'] as num?)?.toDouble() ?? 0.4;

    // The biggest outline fills one column of the row; pieces keep a touch
    // area of at least 72 dp even when they are drawn smaller.
    final unit = min<double>(board.width / n - 8, 120);
    final box = max(Piece.minPieceSize, unit);
    double scaleOf(int rank) =>
        n == 1 ? 1 : minScale + (1 - minScale) * rank / (n - 1);

    final slotY = board.height * 0.24;
    final step = board.width / n;
    final looks = <String, ItemLook>{};
    final targets = <Target>[
      for (var r = 0; r < n; r++)
        Target(
          id: 'slot_$r',
          center: Offset(step * (r + 0.5), slotY),
          size: unit,
          payload: r,
        ),
    ];
    for (final t in targets) {
      looks[t.id] = ItemLook(shape: shape, scale: scaleOf(t.payload! as int));
    }

    final ranks = List<int>.generate(n, (r) => r)..shuffle(rng);
    final homes = layoutGrid(
      count: n,
      width: board.width,
      top: board.height * 0.5,
      bottom: board.height,
      itemSize: box,
    );
    final pieces = <Piece>[
      for (var i = 0; i < n; i++)
        Piece(
          id: 'piece_${ranks[i]}',
          home: homes[i],
          size: box,
          payload: ranks[i],
        ),
    ];
    for (final p in pieces) {
      looks[p.id] = ItemLook(
        shape: shape,
        scale: unit * scaleOf(p.payload! as int) / box,
      );
    }

    return RoundSpec(
      spec: DragGameSpec(
        pieces: pieces,
        targets: targets,
        matches: (p, t) => p.payload == t.payload,
      ),
      looks: looks,
    );
  }
}
