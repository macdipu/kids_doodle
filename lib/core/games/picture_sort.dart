import 'dart:math';
import 'dart:ui';

import 'package:smart_kids_doodle/core/drag_game/drag_models.dart';
import 'package:smart_kids_doodle/core/games/color_sort.dart';
import 'package:smart_kids_doodle/core/games/game_data.dart';
import 'package:smart_kids_doodle/core/games/game_definition.dart';

/// Picture sort (FR-CNT-04, docs/GAMES.md): colour sort with picture cards.
/// The apple and the car go in the red bucket, the banana in the yellow
/// one. The colours, their spoken names and the pictures of each colour
/// come from `games/picture_sort.json` (`colors`); a level says how many
/// colours (`colors`) and pictures per colour (`perColor`) a round has.
/// Played from a colour card (`card`, see [GameData.forCard]) that a colour
/// names as its `card`, that colour is always one of the buckets.
class PictureSortGame extends DragGameDefinition {
  const PictureSortGame();

  @override
  String get id => 'picture_sort';

  @override
  RoundSpec buildRound(GameData data, int level, Random rng, Size board) {
    final cfg = data.level(level);
    final perColor = (cfg['perColor'] as int?) ?? 2;
    final wanted = (cfg['colors'] as int?) ?? 2;
    final all = [
      for (final c
          in (data.extra['colors'] as List? ?? const [])
              .cast<Map<String, dynamic>>())
        (
          name: c['name'] as String,
          color: ColorSortGame.parseRgb(c['rgb'] as String),
          pictures: (c['pictures'] as List).cast<String>(),
          card: c['card'] as String?,
        ),
    ].where((c) => c.pictures.length >= perColor).toList()..shuffle(rng);
    // The called card's colour first, so it is always taken.
    final mine = all.indexWhere((c) => c.card != null && c.card == cfg['card']);
    if (mine > 0) all.insert(0, all.removeAt(mine));
    final colors = all.take(wanted).toList()..shuffle(rng);

    final size = max(Piece.minPieceSize, min<double>(96, board.width / 5));
    final bucketSize = size + 32;
    final bucketCentres = layoutGrid(
      count: colors.length,
      width: board.width,
      top: 0,
      bottom: board.height * 0.44,
      itemSize: bucketSize,
    );
    final looks = <String, ItemLook>{};
    final targets = <Target>[];
    for (final (i, c) in colors.indexed) {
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

    final made = <({String id, String name})>[
      for (final c in colors)
        for (final p in ([...c.pictures]..shuffle(rng)).take(perColor))
          (id: p, name: c.name),
    ]..shuffle(rng);
    final centres = layoutGrid(
      count: made.length,
      width: board.width,
      top: board.height * 0.52,
      bottom: board.height,
      itemSize: size,
    );
    final pieces = [
      for (final (i, m) in made.indexed)
        Piece(id: m.id, home: centres[i], size: size, payload: m.name),
    ];
    for (final m in made) {
      looks[m.id] = ItemLook(shape: 'circle', picture: m.id);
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
