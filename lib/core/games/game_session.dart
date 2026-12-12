import 'dart:math';
import 'dart:ui';

import 'package:smart_kids_doodle/core/drag_game/drag_board.dart';
import 'package:smart_kids_doodle/core/games/difficulty_policy.dart';
import 'package:smart_kids_doodle/core/games/game_data.dart';
import 'package:smart_kids_doodle/core/games/game_definition.dart';
import 'package:smart_kids_doodle/core/games/game_demo.dart';

/// Rounds, misses, hints and difficulty for one play session
/// (`GameHostController` in docs/GAMES.md). No fail state, no timer
/// (FR-GAM-04).
class GameSession {
  GameSession({
    required this.definition,
    required this.data,
    required this.rng,
    int startLevel = 1,
    DifficultyPolicy? policy,
  }) : level = startLevel.clamp(1, data.maxLevel),
       policy = policy ?? DifficultyPolicy(maxLevel: data.maxLevel);

  final GameDefinition definition;
  final GameData data;
  final Random rng;
  final DifficultyPolicy policy;

  int level;
  int roundIndex = 0;
  int totalMisses = 0;
  int _roundMisses = 0;
  int _streak = 0;

  /// Piece that should glow with its matching target after a second miss in
  /// the round (FR-GAM-03). Null when no hint is showing.
  String? hintPieceId;

  int get rounds => data.roundsPerSession;
  bool get isFinished => roundIndex >= rounds;
  int get stars => policy.starsFor(totalMisses);

  /// How this game's demo hand shows the gesture: the game file's choice,
  /// else the game's own (ADR-070).
  DemoStyle get demoStyle => data.demo ?? definition.demo;

  /// The demo for [round] as it stands now, on a board of [size]. A drag
  /// round's comes from its [board]. An answer demo with no move left
  /// falls back to the neutral one; null means no hand.
  GameDemo? demoFor(GameRound round, {required Size size, DragBoard? board}) {
    final style = demoStyle;
    if (style == DemoStyle.none) return null;
    if (board != null) {
      return style == DemoStyle.answer
          ? board.answerDemo() ?? board.neutralDemo()
          : board.neutralDemo();
    }
    return style == DemoStyle.answer
        ? round.answerDemo() ?? round.neutralDemo(size)
        : round.neutralDemo(size);
  }

  GameRound startRound(Size board) {
    _roundMisses = 0;
    hintPieceId = null;
    return definition.buildRound(data, level, rng, board);
  }

  void correct() {
    _streak++;
    hintPieceId = null;
  }

  /// A miss: a wrong drop, or two cards that do not match. [hintId] is the
  /// item to glow (with its match) after the second miss in the round.
  void wrong(String hintId) {
    _streak = 0;
    _roundMisses++;
    totalMisses++;
    if (_roundMisses >= 2) hintPieceId = hintId;
  }

  /// Ends the round and adapts the level for the next one.
  void roundComplete() {
    roundIndex++;
    level = policy.next(
      level: level,
      streak: _streak,
      roundMisses: _roundMisses,
    );
    if (_roundMisses >= 2 || _streak >= 3) _streak = 0;
  }
}
