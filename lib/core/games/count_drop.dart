import 'dart:math';
import 'dart:ui';

import 'package:smart_kids_doodle/core/drag_game/drag_models.dart';
import 'package:smart_kids_doodle/core/games/game_data.dart';
import 'package:smart_kids_doodle/core/games/game_definition.dart';

/// Count and drop (docs/GAMES.md): the basket shows a number, which is also
/// spoken; the child drops items in, hearing the count, until it is
/// reached. There are spare items, so the child has to stop at the number.
/// Level 3 starts with some items already in the basket and the child adds
/// the rest (`games/count_drop.json`: `min`, `max`, `spare`, `givenMin`,
/// `givenMax`, `items`).
class CountDropGame extends GameDefinition {
  const CountDropGame();

  static const basketId = 'basket';
  static const basketColor = Color(0xFFFFCC80);
  static const itemColors = [
    Color(0xFFE53935),
    Color(0xFF1E88E5),
    Color(0xFF43A047),
    Color(0xFF8E24AA),
  ];

  @override
  String get id => 'count_drop';

  @override
  RoundSpec buildRound(GameData data, int level, Random rng, Size board) {
    final cfg = data.level(level);
    final lo = cfg['min'] as int;
    final hi = cfg['max'] as int;
    final spare = (cfg['spare'] as int?) ?? 2;
    final givenMin = (cfg['givenMin'] as int?) ?? 0;
    final givenMax = (cfg['givenMax'] as int?) ?? 0;
    final items = (cfg['items'] as List).cast<String>();

    // Never give as many as the number itself: the child always adds one.
    final base = max(lo, givenMin + 1);
    final target = base + rng.nextInt(hi - base + 1);
    final given = givenMax == 0
        ? 0
        : givenMin + rng.nextInt(min(givenMax, target - 1) - givenMin + 1);
    final shape = items[rng.nextInt(items.length)];
    final color = itemColors[rng.nextInt(itemColors.length)];

    final basketSize = min(board.width * 0.55, min<double>(board.height * 0.4, 200));
    final basket = Target(
      id: basketId,
      center: Offset(board.width / 2, board.height * 0.26),
      size: basketSize,
      capacity: target,
    );

    final loose = target - given + spare;
    final box = max(Piece.minPieceSize, min<double>(88, board.width / 5));
    final homes = layoutGrid(
      count: loose,
      width: board.width,
      top: board.height * 0.52,
      bottom: board.height,
      itemSize: box,
    );
    final look = ItemLook(shape: shape, color: color);
    final pieces = <Piece>[
      for (var i = 0; i < given; i++)
        Piece(id: 'given_$i', home: basket.center, size: box),
      for (var i = 0; i < loose; i++)
        Piece(id: 'item_$i', home: homes[i], size: box),
    ];

    return RoundSpec(
      spec: DragGameSpec(
        pieces: pieces,
        targets: [basket],
        matches: (_, _) => true,
        completeAt: target,
        initiallyPlaced: {for (var i = 0; i < given; i++) 'given_$i': basketId},
      ),
      looks: {
        basketId: ItemLook(
          shape: 'bucket',
          color: basketColor,
          style: LookStyle.bucket,
          label: '$target',
        ),
        for (final p in pieces) p.id: look,
      },
      prompt: '$target',
      sayOnCorrect: (board, _) => '${board.placedIdsOn(basketId).length}',
    );
  }
}
