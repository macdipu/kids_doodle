import 'dart:math';
import 'dart:ui';

import 'package:smart_kids_doodle/core/games/game_data.dart';
import 'package:smart_kids_doodle/core/games/game_definition.dart';
import 'package:smart_kids_doodle/core/games/shape_sorter.dart';

/// Shadow match (docs/GAMES.md): drop each coloured shape onto its dark
/// silhouette. Level 1 has 3 shapes, level 2 has 6, level 3 uses shapes
/// that look alike (circle and oval, square and rectangle, ...). The shapes
/// come from `games/shadow_match.json`.
///
/// The layout and match rule are the shape sorter's; only the targets look
/// different, so the round is built by it and then given silhouette looks.
class ShadowMatchGame extends DragGameDefinition {
  const ShadowMatchGame();

  static const silhouetteColor = Color(0xFF37474F);

  @override
  String get id => 'shadow_match';

  @override
  RoundSpec buildRound(GameData data, int level, Random rng, Size board) {
    // Shadows are never turned: the outline itself is the clue.
    final cfg = {...data.level(level), 'rotatedHoles': false};
    final base = const ShapeSorterGame().buildRound(
      GameData(id: id, levels: [cfg]),
      1,
      rng,
      board,
    );
    return RoundSpec(
      spec: base.spec,
      looks: {
        for (final t in base.spec.targets)
          t.id: ItemLook(
            shape: t.payload! as String,
            color: silhouetteColor,
            style: LookStyle.silhouette,
          ),
      },
    );
  }
}
