import 'dart:math';
import 'dart:ui';

import 'package:smart_kids_doodle/core/drag_game/drag_models.dart';
import 'package:smart_kids_doodle/core/games/game_data.dart';
import 'package:smart_kids_doodle/core/games/game_definition.dart';

/// Build a picture (docs/GAMES.md): put shapes into the slots of a picture
/// (a house is a square and a triangle). Guided levels outline every slot;
/// the free level shows only the picture's grey shadow. Pictures are parts
/// in a unit square, listed once in `games/build_picture.json` under
/// `pictures`; each level names the pictures it uses and whether it is
/// `guided`.
class BuildPictureGame extends DragGameDefinition {
  const BuildPictureGame();

  static const shadowColor = Color(0xFFB0BEC5);

  @override
  String get id => 'build_picture';

  @override
  RoundSpec buildRound(GameData data, int level, Random rng, Size board) {
    final cfg = data.level(level);
    final names = (cfg['pictures'] as List).cast<String>();
    final guided = cfg['guided'] != false;
    final all = (data.extra['pictures'] as Map).cast<String, dynamic>();
    final parts = (all[names[rng.nextInt(names.length)]] as List)
        .cast<Map<String, dynamic>>();

    // The picture sits in a square at the top; the tray is below it.
    final side = min(board.width, board.height * 0.5);
    final origin = Offset((board.width - side) / 2, 0);

    final looks = <String, ItemLook>{};
    final rotations = <String, double>{};
    final targets = <Target>[];
    final pieceLooks = <ItemLook>[];
    for (var i = 0; i < parts.length; i++) {
      final part = parts[i];
      final shape = part['shape'] as String;
      final t = Target(
        id: 'slot_$i',
        center:
            origin +
            Offset(
              (part['x'] as num).toDouble() * side,
              (part['y'] as num).toDouble() * side,
            ),
        size: (part['size'] as num).toDouble() * side,
        payload: shape,
      );
      targets.add(t);
      final turn = ((part['rotate'] as num?) ?? 0).toDouble();
      if (turn != 0) rotations[t.id] = turn * pi / 180;
      looks[t.id] = guided
          ? ItemLook(shape: shape)
          : ItemLook(
              shape: shape,
              color: shadowColor,
              style: LookStyle.silhouette,
            );
      pieceLooks.add(
        ItemLook(shape: shape, color: _rgb(part['rgb'] as String?)),
      );
    }

    final box = max(Piece.minPieceSize, min<double>(96, board.width / 4.2));
    final order = List<int>.generate(parts.length, (i) => i)..shuffle(rng);
    final homes = layoutGrid(
      count: parts.length,
      width: board.width,
      top: side + 24,
      bottom: board.height,
      itemSize: box,
    );
    final pieces = <Piece>[];
    for (var i = 0; i < order.length; i++) {
      final k = order[i];
      final p = Piece(
        id: 'part_$k',
        home: homes[i],
        size: box,
        payload: targets[k].payload,
      );
      pieces.add(p);
      looks[p.id] = pieceLooks[k];
    }

    return RoundSpec(
      spec: DragGameSpec(
        pieces: pieces,
        targets: targets,
        // Any piece of the right shape fits (either wheel of a car).
        matches: (p, t) => p.payload == t.payload,
      ),
      looks: looks,
      targetRotations: rotations,
    );
  }

  static Color? _rgb(String? hex) => hex == null
      ? null
      : Color(0xFF000000 | int.parse(hex.substring(1), radix: 16));
}
