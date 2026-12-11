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
///
/// A level with a `take` block (`min`, `max`, `removeMin`, `removeMax`) also
/// plays "take away" in half of its rounds: the basket starts too full and
/// the child drags items out to a tray until the basket holds the number,
/// hearing what is left after each one.
class CountDropGame extends DragGameDefinition {
  const CountDropGame();

  static const basketId = 'basket';
  static const trayId = 'tray';
  static const basketColor = Color(0xFFFFCC80);
  static const trayColor = Color(0xFFB0BEC5);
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
    final items = (cfg['items'] as List).cast<String>();
    final look = ItemLook(
      shape: items[rng.nextInt(items.length)],
      color: itemColors[rng.nextInt(itemColors.length)],
    );
    final take = (cfg['take'] as Map?)?.cast<String, dynamic>();
    if (take != null && rng.nextBool()) {
      return _takeAway(take, look, rng, board);
    }
    return _add(cfg, look, rng, board);
  }

  RoundSpec _add(
    Map<String, dynamic> cfg,
    ItemLook look,
    Random rng,
    Size board,
  ) {
    final lo = cfg['min'] as int;
    final hi = cfg['max'] as int;
    final spare = (cfg['spare'] as int?) ?? 2;
    final givenMin = (cfg['givenMin'] as int?) ?? 0;
    final givenMax = (cfg['givenMax'] as int?) ?? 0;

    // Never give as many as the number itself: the child always adds one.
    final base = max(lo, givenMin + 1);
    final target = base + rng.nextInt(hi - base + 1);
    final given = givenMax == 0
        ? 0
        : givenMin + rng.nextInt(min(givenMax, target - 1) - givenMin + 1);

    final basketSize = min(
      board.width * 0.55,
      min<double>(board.height * 0.4, 200),
    );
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

  /// The items rest on a big basket under a sign with the number; the tray
  /// below takes exactly the extra ones, so the round ends when the basket
  /// holds the number and a further item goes back.
  RoundSpec _takeAway(
    Map<String, dynamic> take,
    ItemLook look,
    Random rng,
    Size board,
  ) {
    final lo = take['min'] as int;
    final hi = take['max'] as int;
    final removeMin = take['removeMin'] as int;
    final removeMax = take['removeMax'] as int;
    final target = lo + rng.nextInt(hi - lo + 1);
    final remove = removeMin + rng.nextInt(removeMax - removeMin + 1);
    final start = target + remove;

    final w = board.width;
    final h = board.height;
    final signSize = min<double>(72, h * 0.12);
    final basketSize = min(w * 0.9, h * 0.52);
    final box = max(Piece.minPieceSize, min<double>(88, w / 5));
    const gap = 16.0;
    // At least 3 a row, even if they reach over the rim of a small basket.
    final gridWidth = max(basketSize * 0.9, min(w * 0.95, 3 * box + 2 * gap));
    // Rows packed together in the middle of the basket (a tablet has room
    // to spare), but never closer than one piece apart.
    final cols = max(1, min(start, ((gridWidth + gap) / (box + gap)).floor()));
    final rows = (start / cols).ceil();
    final gridHeight = min(h * 0.46, rows * (box + gap * 1.5));
    final gridTop = h * 0.39 - gridHeight / 2;
    final homes = [
      for (final o in layoutGrid(
        count: start,
        width: gridWidth,
        top: gridTop,
        bottom: gridTop + gridHeight,
        itemSize: box,
      ))
        o + Offset((w - gridWidth) / 2, 0),
    ];
    final tray = Target(
      id: trayId,
      center: Offset(w / 2, h * 0.83),
      size: min(w * 0.45, min<double>(h * 0.28, 160)),
      capacity: remove,
    );
    final pieces = [
      for (var i = 0; i < start; i++)
        Piece(id: 'item_$i', home: homes[i], size: box),
    ];

    return RoundSpec(
      spec: DragGameSpec(
        pieces: pieces,
        targets: [tray],
        matches: (_, _) => true,
        completeAt: remove,
      ),
      decorations: [
        BoardDecoration(
          center: Offset(w / 2, h * 0.38),
          size: basketSize,
          look: const ItemLook(shape: 'bucket', color: basketColor),
        ),
        BoardDecoration(
          center: Offset(w / 2, signSize / 2 + h * 0.01),
          size: signSize,
          look: ItemLook(shape: 'circle', color: basketColor, label: '$target'),
        ),
      ],
      looks: {
        trayId: const ItemLook(
          shape: 'bucket',
          color: trayColor,
          style: LookStyle.bucket,
        ),
        for (final p in pieces) p.id: look,
      },
      prompt: '$target',
      sayOnCorrect: (board, _) => '${start - board.placedIdsOn(trayId).length}',
    );
  }
}
