import 'dart:math';
import 'dart:ui';

import 'package:smart_kids_doodle/core/games/game_data.dart';
import 'package:smart_kids_doodle/core/games/game_definition.dart';
import 'package:smart_kids_doodle/core/games/game_demo.dart';

/// One balloon. It rises at [speed] and comes back in at the bottom after
/// leaving the top, so a child never runs out of time to reach it.
class Balloon {
  const Balloon({
    required this.id,
    required this.cardId,
    required this.x,
    required this.speed,
    required this.offset,
    required this.color,
  });

  final String id;

  /// The letter or number card written on it.
  final String cardId;

  /// Centre across the board, 0–1.
  final double x;

  /// Rise speed, board heights per second.
  final double speed;

  /// Where on its loop it starts, 0–1.
  final double offset;

  /// Index into the board's balloon colours.
  final int color;
}

/// What a tap on a balloon did.
enum BalloonTap {
  /// Nothing: popped already, or the round is over.
  ignored,

  /// A balloon with the called card: it pops.
  correct,

  /// Another balloon: it wobbles and counts as a miss.
  wrong,
}

/// Balloon pop (FR-GAM-01): a letter or number is shown and spoken and
/// balloons float up; the child pops the ones that carry it. Pure Dart:
/// positions are a function of time, the host animates and hit-tests.
class BalloonPopRound extends GameRound {
  BalloonPopRound({
    required this.target,
    required this.balloons,
    required this.size,
    required this.board,
    required this.targetRect,
  });

  /// The card being called.
  final String target;
  final List<Balloon> balloons;

  /// Balloon width (dp); a balloon is 1.25 times as tall.
  final double size;
  final Size board;

  /// Where the called card is shown (a tap says it again).
  final Rect targetRect;

  final Set<int> popped = {};

  int get targets => balloons.where((b) => b.cardId == target).length;
  bool get isComplete => popped.length == targets;

  /// Balloons fly, so the hand taps the middle of the sky instead of
  /// chasing one (ADR-070).
  @override
  GameDemo neutralDemo(Size board) =>
      TapDemo(Offset(board.width / 2, (skyTop + board.height) / 2));

  /// The first balloon with the called card that is not popped, for hints.
  int get nextTarget =>
      [
        for (var i = 0; i < balloons.length; i++)
          if (balloons[i].cardId == target && !popped.contains(i)) i,
      ].firstOrNull ??
      -1;

  /// Top of the area balloons fly through (below the called card).
  double get skyTop => targetRect.bottom;

  /// Centre of balloon [i] at [t] seconds: it rises from just below the
  /// board to just above the sky and starts again, with a gentle sway.
  Offset centerAt(int i, double t) {
    final b = balloons[i];
    final h = size * 1.25;
    final travel = board.height - skyTop + h * 2;
    final along = (b.offset + t * b.speed * board.height / travel) % 1.0;
    final y = board.height + h - along * travel;
    final sway = sin(t * 1.3 + i * 1.7) * size * 0.15;
    final margin = size / 2 + size * 0.15;
    final x = margin + b.x * (board.width - margin * 2) + sway;
    return Offset(x, y);
  }

  Rect rectAt(int i, double t) =>
      Rect.fromCenter(center: centerAt(i, t), width: size, height: size * 1.25);

  /// The balloon under [p] at [t] (the one drawn on top), or -1. A touch is
  /// accepted a little outside the balloon, since balloons move.
  int hit(Offset p, double t) {
    for (var i = balloons.length - 1; i >= 0; i--) {
      if (popped.contains(i)) continue;
      final r = rectAt(i, t);
      if (r.top < skyTop - size * 0.4) continue; // under the card strip
      if (r.inflate(size * 0.12).contains(p)) return i;
    }
    return -1;
  }

  BalloonTap tap(int i) {
    if (isComplete || i < 0 || i >= balloons.length || popped.contains(i)) {
      return BalloonTap.ignored;
    }
    if (balloons[i].cardId != target) return BalloonTap.wrong;
    popped.add(i);
    return BalloonTap.correct;
  }
}

/// Deals balloon pop rounds. The file lists `pools` (name to card ids in
/// order, such as letters A–Z and numbers 0–20). Each level gives
/// `balloons` (how many), `targets` (how many carry the called card) and
/// `speed` (board heights per second). When the host names the card being
/// played (`card`, see [GameData.forCard]) and a pool has it, that card is
/// called and the other balloons come from its pool.
class BalloonPopGame extends GameDefinition {
  const BalloonPopGame();

  /// Balloons never get bigger than this (dp).
  static const maxBalloon = 120.0;

  /// Nor smaller (touch targets ≥ 64 dp).
  static const minBalloon = 72.0;

  /// Number of balloon colours the board draws.
  static const colors = 6;

  @override
  String get id => 'balloon_pop';

  @override
  BalloonPopRound buildRound(GameData data, int level, Random rng, Size board) {
    final pools = [
      for (final p in (data.extra['pools'] as Map).values)
        (p as List).cast<String>(),
    ];
    final spec = data.level(level);
    final card = spec['card'];
    final pool =
        pools.where((p) => p.contains(card)).firstOrNull ??
        pools[rng.nextInt(pools.length)];
    final target = pool.contains(card)
        ? card as String
        : pool[rng.nextInt(pool.length)];
    final count = spec['balloons'] as int;
    final targets = min(spec['targets'] as int, count - 1);
    final others = [...pool.where((c) => c != target)]..shuffle(rng);
    final cards = [
      for (var i = 0; i < targets; i++) target,
      for (var i = 0; i < count - targets; i++) others[i % others.length],
    ]..shuffle(rng);

    final targetRect = Rect.fromLTWH(0, 0, board.width, board.height * 0.2);
    // Balloons spread across the width in lanes, so they rarely cover each
    // other.
    final lanes = max(
      2,
      min(count, (board.width / (minBalloon * 1.1)).floor()),
    );
    final size = min(maxBalloon, max(minBalloon, board.width / lanes * 0.85));
    final speed = (spec['speed'] as num).toDouble();
    final laneOrder = [for (var i = 0; i < count; i++) i % lanes]..shuffle(rng);
    return BalloonPopRound(
      target: target,
      size: size,
      board: board,
      targetRect: targetRect,
      balloons: [
        for (var i = 0; i < count; i++)
          Balloon(
            id: 'b$i',
            cardId: cards[i],
            x: lanes == 1 ? 0.5 : laneOrder[i] / (lanes - 1),
            speed: speed * (0.85 + rng.nextDouble() * 0.3),
            // Spread along the loop so the sky is never empty.
            offset: (i / count + rng.nextDouble() * 0.1) % 1.0,
            color: rng.nextInt(colors),
          ),
      ],
    );
  }
}
