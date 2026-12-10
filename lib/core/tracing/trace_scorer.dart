import 'package:smart_kids_doodle/core/domain/enums.dart';

class TraceScore {
  const TraceScore({required this.accuracy, required this.stars});

  /// 0..100
  final int accuracy;

  /// 1..3
  final int stars;
}

/// docs/TRACING_ENGINE.md → Scoring.
class TraceScorer {
  const TraceScorer();

  static int starsFor(int accuracy) =>
      accuracy < 50 ? 1 : (accuracy < 80 ? 2 : 3);

  /// [strokeProgress] is each stroke's final progress (0..1).
  TraceScore score({
    required List<double> strokeProgress,
    required int insideSamples,
    required int totalSamples,
    required TraceMode mode,
  }) {
    final coverage = strokeProgress.isEmpty
        ? 0.0
        : strokeProgress.reduce((a, b) => a + b) / strokeProgress.length;
    final precision = totalSamples == 0 ? 1.0 : insideSamples / totalSamples;
    final accuracy = (100 * coverage * (0.4 + 0.6 * precision)).round();
    // Dot-guide mode always earns full stars on completion.
    final stars = mode == TraceMode.dotGuide ? 3 : starsFor(accuracy);
    return TraceScore(accuracy: accuracy.clamp(0, 100), stars: stars);
  }
}
