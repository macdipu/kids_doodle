import 'dart:math';
import 'dart:ui';

import 'package:smart_kids_doodle/core/games/game_data.dart';
import 'package:smart_kids_doodle/core/games/game_definition.dart';
import 'package:smart_kids_doodle/core/games/shape_sorter.dart';

/// Shadow match (docs/GAMES.md): drop each coloured shape onto its dark
/// silhouette. Level 1 has 3 shapes, level 2 has 6, level 3 uses shapes
/// that look alike (circle and oval, square and rectangle, ...). The shapes
/// come from `games/shadow_match.json`. A level with `colors` (ADR-061)
/// deals every shape in every colour, and each shadow is a dark shade of
/// its piece's colour, so both shape and colour must match.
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
        ...base.looks,
        for (final t in base.spec.targets)
          t.id: ItemLook(
            shape: base.looks[t.id]?.shape ?? t.payload! as String,
            color: shadowOf(base.looks[t.id]?.color),
            style: LookStyle.silhouette,
          ),
      },
    );
  }

  /// The shadow of a piece in [color]: the plain dark grey, or on a colour
  /// level a dark shade of that colour that still reads as it.
  static Color shadowOf(Color? color) => color == null
      ? silhouetteColor
      : Color.lerp(color, const Color(0xFF000000), 0.35)!;
}
