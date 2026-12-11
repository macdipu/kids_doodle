import 'dart:math';
import 'dart:ui';

import 'package:smart_kids_doodle/core/drag_game/drag_models.dart';
import 'package:smart_kids_doodle/core/games/game_data.dart';
import 'package:smart_kids_doodle/core/games/game_definition.dart';

/// Feed the monster (FR-GAM-01): the monster asks for a letter or number
/// (spoken); cookies carry letters or numbers; the child drags the ones
/// with the called card into its mouth. Others bounce back and count as a
/// miss. A drag game on the shared board.
///
/// The file lists `pools` (name to card ids, such as letters A–Z and
/// numbers 0–20) and `labels` (card id to the character drawn on a cookie,
/// so no card lookup is needed here). Each level gives `foods` (cookies on
/// the board) and `right` (how many carry the called card). When the host
/// names the card being played (`card`, see [GameData.forCard]) and a pool
/// has it, that card is called and the other cookies come from its pool.
class FeedMonsterGame extends DragGameDefinition {
  const FeedMonsterGame();

  /// Said after each cookie the monster eats.
  static const yum = 'Yum!';

  static const monsterColor = Color(0xFF8E24AA);
  static const mouthColor = Color(0xFF4A148C);
  static const cookieColors = [
    Color(0xFFD7A86E),
    Color(0xFFFFB74D),
    Color(0xFFF48FB1),
    Color(0xFF81C784),
  ];

  @override
  String get id => 'feed_monster';

  @override
  RoundSpec buildRound(GameData data, int level, Random rng, Size board) {
    final pools = [
      for (final p in (data.extra['pools'] as Map).values)
        (p as List).cast<String>(),
    ];
    final labels = (data.extra['labels'] as Map).cast<String, String>();
    final spec = data.level(level);
    final card = spec['card'];
    final pool =
        pools.where((p) => p.contains(card)).firstOrNull ??
        pools[rng.nextInt(pools.length)];
    final target = pool.contains(card)
        ? card as String
        : pool[rng.nextInt(pool.length)];
    final count = spec['foods'] as int;
    final right = min(spec['right'] as int, count - 1);
    final others = [...pool.where((c) => c != target)]..shuffle(rng);
    final foods = [
      for (var i = 0; i < right; i++) target,
      for (var i = 0; i < count - right; i++) others[i % others.length],
    ]..shuffle(rng);

    // The monster in the top half, the cookies along the bottom.
    final monsterSize = min<double>(
      260,
      min(board.width * 0.6, board.height * 0.42),
    );
    final monsterCentre = Offset(board.width / 2, board.height * 0.26);
    final size = max(Piece.minPieceSize, min<double>(96, board.width / 5));
    final centres = layoutGrid(
      count: count,
      width: board.width,
      top: board.height * 0.56,
      bottom: board.height,
      itemSize: size,
    );
    final mouth = Target(
      id: 'monster',
      center: monsterCentre,
      size: monsterSize,
      payload: target,
      capacity: right,
    );
    final h = monsterSize / 2;
    return RoundSpec(
      prompt: labels[target] ?? target,
      sayOnCorrect: (_, _) => yum,
      spec: DragGameSpec(
        pieces: [
          for (final (i, f) in foods.indexed)
            Piece(id: 'food_$i', home: centres[i], size: size, payload: f),
        ],
        targets: [mouth],
        matches: (p, t) => p.payload == t.payload,
        completeAt: right,
      ),
      looks: {
        mouth.id: const ItemLook(
          shape: 'monster',
          color: monsterColor,
          style: LookStyle.mouth,
        ),
        for (final (i, f) in foods.indexed)
          'food_$i': ItemLook(
            shape: 'circle',
            color: cookieColors[i % cookieColors.length],
            label: labels[f] ?? '',
          ),
      },
      decorations: [
        // Two horns and a wide open mouth; no eyes (picture style).
        for (final side in [-1, 1])
          BoardDecoration(
            center: monsterCentre + Offset(side * h * 0.55, -h * 0.98),
            size: h * 0.42,
            look: const ItemLook(shape: 'triangle', color: Color(0xFFFFCA28)),
          ),
        BoardDecoration(
          center: monsterCentre + Offset(0, -h * 0.12),
          size: h * 1.05,
          look: const ItemLook(shape: 'oval', color: mouthColor),
        ),
        // A bib that shows what the monster wants.
        BoardDecoration(
          center: monsterCentre + Offset(0, h * 0.55),
          size: h * 0.62,
          look: ItemLook(
            shape: 'circle',
            color: const Color(0xFFFFFFFF),
            label: labels[target] ?? '',
          ),
        ),
      ],
    );
  }
}
