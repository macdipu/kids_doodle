import 'package:smart_kids_doodle/core/games/game_demo.dart';

/// Round data for one game, read from `games/<game_id>.json`
/// (docs/CONTENT_SPEC.md). Only the fields shared by all games live here;
/// each game reads its own keys from [levels], and keys shared by every
/// level (build a picture's `pictures`) from [extra].
class GameData {
  const GameData({
    required this.id,
    required this.levels,
    this.roundsPerSession = 3,
    this.extra = const {},
  });

  factory GameData.fromJson(Map<String, dynamic> json) {
    final levels = (json['levels'] as List)
        .cast<Map<String, dynamic>>()
        .map(Map<String, dynamic>.unmodifiable)
        .toList();
    if (levels.isEmpty) throw const FormatException('game has no levels');
    return GameData(
      id: json['id'] as String,
      roundsPerSession: (json['roundsPerSession'] as int?) ?? 3,
      levels: levels,
      extra: Map<String, dynamic>.unmodifiable(json),
    );
  }

  final String id;
  final int roundsPerSession;

  /// One map per level, index 0 = level 1.
  final List<Map<String, dynamic>> levels;

  /// The whole file, for keys that are not per level.
  final Map<String, dynamic> extra;

  int get maxLevel => levels.length;

  /// How the demo hand shows this game (`"demo"`: answer, neutral or
  /// none, ADR-070); null leaves it to the game.
  DemoStyle? get demo => DemoStyle.parse(extra['demo']);

  /// This game for a card of [group]: keys the file gives under
  /// `byGroup.<group>` (picture memory's `faces` for animals) are added to
  /// every level; a level's own keys win. Unchanged when there are none.
  GameData forGroup(String group) {
    final extraKeys = (extra['byGroup'] as Map?)?[group];
    if (extraKeys is! Map<String, dynamic>) return this;
    return GameData(
      id: id,
      roundsPerSession: roundsPerSession,
      levels: [
        for (final l in levels) Map.unmodifiable({...extraKeys, ...l}),
      ],
      extra: extra,
    );
  }

  /// This game played from card [cardId]: every level gets `card`, so a
  /// game can ask about that card (letter to picture asks for its letter).
  /// Games that do not read `card` are unaffected.
  GameData forCard(String cardId) => GameData(
    id: id,
    roundsPerSession: roundsPerSession,
    levels: [
      for (final l in levels) Map.unmodifiable({...l, 'card': cardId}),
    ],
    extra: extra,
  );

  Map<String, dynamic> level(int n) => levels[(n - 1).clamp(0, maxLevel - 1)];
}
