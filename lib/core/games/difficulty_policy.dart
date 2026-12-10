/// Adaptive difficulty (FR-GAM-02): 3 correct in a row → +1 level,
/// 2 misses in a round → −1 level. Levels run 1..[maxLevel].
class DifficultyPolicy {
  const DifficultyPolicy({this.maxLevel = 3});

  final int maxLevel;

  /// Level for the next round. [streak] is consecutive correct drops
  /// (carried across rounds); [roundMisses] is misses in the round just ended.
  int next({
    required int level,
    required int streak,
    required int roundMisses,
  }) {
    if (roundMisses >= 2) return (level - 1).clamp(1, maxLevel);
    if (streak >= 3) return (level + 1).clamp(1, maxLevel);
    return level;
  }

  /// Stars for a whole session: misses ≤ 1 → 3, ≤ 4 → 2, else 1.
  int starsFor(int totalMisses) {
    if (totalMisses <= 1) return 3;
    if (totalMisses <= 4) return 2;
    return 1;
  }
}
