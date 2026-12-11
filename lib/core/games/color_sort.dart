import 'dart:math';
import 'dart:ui';

import 'package:smart_kids_doodle/core/drag_game/drag_models.dart';
import 'package:smart_kids_doodle/core/games/game_data.dart';
import 'package:smart_kids_doodle/core/games/game_definition.dart';

/// Color sort (docs/GAMES.md): drop each item into the bucket of its colour.
/// Each bucket takes several items. Level 1 has 2 colours, level 2 has 4,
/// level 3 has shades of one colour. Colours, their spoken names and the
/// item shapes come from `games/color_sort.json`. Played from a colour card
/// (`card`, see [GameData.forCard]) that `cardColors` lists, a level marked
/// `withCard` always has that card's colour: it takes the place of one of
/// the level's colours unless it is already there.
class ColorSortGame extends DragGameDefinition {
  const ColorSortGame();

  @override
  String get id => 'color_sort';

  @override
  RoundSpec buildRound(GameData data, int level, Random rng, Size board) {
    final cfg = data.level(level);
    final colors = [
      for (final c in (cfg['colors'] as List).cast<Map<String, dynamic>>())
        (name: c['name'] as String, color: parseRgb(c['rgb'] as String)),
    ];
    final fromCard = (data.extra['cardColors'] as Map?)?[cfg['card']];
    if (cfg['withCard'] == true &&
        fromCard is Map &&
        !colors.any((c) => c.name == fromCard['name'])) {
      colors[rng.nextInt(colors.length)] = (
        name: fromCard['name'] as String,
        color: parseRgb(fromCard['rgb'] as String),
      );
    }
    final items = (cfg['items'] as List).cast<String>();
    final perColor = (cfg['itemsPerColor'] as int?) ?? 2;

    final size = max(Piece.minPieceSize, min<double>(88, board.width / 5));
    final bucketSize = size + 32;
    final bucketCentres = layoutGrid(
      count: colors.length,
      width: board.width,
      top: 0,
      bottom: board.height * 0.44,
      itemSize: bucketSize,
    );

    final bucketOrder = [...colors]..shuffle(rng);
    final looks = <String, ItemLook>{};
    final targets = <Target>[];
    for (var i = 0; i < bucketOrder.length; i++) {
      final c = bucketOrder[i];
      final t = Target(
        id: 'bucket_${c.name}',
        center: bucketCentres[i],
        size: bucketSize,
        payload: c.name,
        capacity: perColor,
      );
      targets.add(t);
      looks[t.id] = ItemLook(
        shape: 'bucket',
        color: c.color,
        style: LookStyle.bucket,
      );
    }

    // Items of one colour get different shapes where there are enough, so
    // the child sorts by colour and not by shape.
    final made = <({String id, String name, ItemLook look})>[];
    for (final c in colors) {
      final shapes = [...items]..shuffle(rng);
      for (var k = 0; k < perColor; k++) {
        made.add((
          id: 'piece_${c.name}_$k',
          name: c.name,
          look: ItemLook(shape: shapes[k % shapes.length], color: c.color),
        ));
      }
    }
    made.shuffle(rng);
    final pieceCentres = layoutGrid(
      count: made.length,
      width: board.width,
      top: board.height * 0.52,
      bottom: board.height,
      itemSize: size,
    );
    final pieces = <Piece>[
      for (var i = 0; i < made.length; i++)
        Piece(
          id: made[i].id,
          home: pieceCentres[i],
          size: size,
          payload: made[i].name,
        ),
    ];
    for (final m in made) {
      looks[m.id] = m.look;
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

  /// `#RRGGBB` → an opaque colour.
  static Color parseRgb(String hex) =>
      Color(0xFF000000 | int.parse(hex.substring(1), radix: 16));
}
