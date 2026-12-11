import 'dart:math';
import 'dart:ui';

import 'package:smart_kids_doodle/core/drag_game/drag_models.dart';
import 'package:smart_kids_doodle/core/games/game_data.dart';
import 'package:smart_kids_doodle/core/games/game_definition.dart';

/// Number train (docs/GAMES.md): numbered blocks go into the train's cars in
/// counting order, left to right behind the engine. Level 1 is 1–5, level 2
/// is a run of numbers from 1–10, level 3 shows most cars filled in and the
/// child adds the missing ones (`games/number_train.json`: `from`, `to`,
/// `cars`, `missing`).
class NumberTrainGame extends DragGameDefinition {
  const NumberTrainGame();

  static const carColor = Color(0xFFFFB74D);
  static const engineColor = Color(0xFFE53935);

  @override
  String get id => 'number_train';

  @override
  RoundSpec buildRound(GameData data, int level, Random rng, Size board) {
    final cfg = data.level(level);
    final from = cfg['from'] as int;
    final to = cfg['to'] as int;
    final cars = cfg['cars'] as int;
    final missing = (cfg['missing'] as int?) ?? cars;

    final first = from + rng.nextInt(to - from - cars + 2);
    final numbers = [for (var i = 0; i < cars; i++) first + i];
    // Which cars the child fills; with all of them missing that is every car.
    final open = ([...numbers]..shuffle(rng)).take(missing).toSet();

    // Engine plus the cars in one row along the top.
    final step = board.width / (cars + 1);
    final carSize = min<double>(step - 6, 110);
    final y = board.height * 0.24;
    Offset at(int slot) => Offset(step * (slot + 0.5), y);

    final looks = <String, ItemLook>{};
    final targets = <Target>[];
    final decorations = <BoardDecoration>[
      BoardDecoration(
        center: at(0),
        size: carSize,
        look: const ItemLook(shape: 'engine', color: engineColor),
      ),
    ];
    for (var i = 0; i < cars; i++) {
      final n = numbers[i];
      if (open.contains(n)) {
        final t = Target(
          id: 'car_$n',
          center: at(i + 1),
          size: carSize,
          payload: '$n',
        );
        targets.add(t);
        looks[t.id] = const ItemLook(shape: 'square', style: LookStyle.hole);
      } else {
        decorations.add(
          BoardDecoration(
            center: at(i + 1),
            size: carSize,
            look: ItemLook(shape: 'square', color: carColor, label: '$n'),
          ),
        );
      }
    }

    final box = max(Piece.minPieceSize, min<double>(96, board.width / 4.5));
    final order = [...open]..shuffle(rng);
    final homes = layoutGrid(
      count: order.length,
      width: board.width,
      top: board.height * 0.5,
      bottom: board.height,
      itemSize: box,
    );
    final pieces = <Piece>[
      for (var i = 0; i < order.length; i++)
        Piece(
          id: 'block_${order[i]}',
          home: homes[i],
          size: box,
          payload: '${order[i]}',
        ),
    ];
    for (final p in pieces) {
      // The painter shrinks a placed block to fit its car.
      looks[p.id] = ItemLook(
        shape: 'square',
        color: carColor,
        label: p.payload! as String,
      );
    }

    return RoundSpec(
      spec: DragGameSpec(
        pieces: pieces,
        targets: targets,
        matches: (p, t) => p.payload == t.payload,
      ),
      looks: looks,
      decorations: decorations,
    );
  }
}
