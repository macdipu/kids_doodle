/// Round data for one game, read from `games/<game_id>.json`
/// (docs/CONTENT_SPEC.md). Only the fields shared by all games live here;
/// each game reads its own keys from [levels].
class GameData {
  const GameData({
    required this.id,
    required this.levels,
    this.roundsPerSession = 3,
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
    );
  }

  final String id;
  final int roundsPerSession;

  /// One map per level, index 0 = level 1.
  final List<Map<String, dynamic>> levels;

  int get maxLevel => levels.length;

  Map<String, dynamic> level(int n) => levels[(n - 1).clamp(0, maxLevel - 1)];
}
