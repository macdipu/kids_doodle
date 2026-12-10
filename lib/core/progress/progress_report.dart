import 'package:smart_kids_doodle/core/domain/enums.dart';

/// Minutes played on one local calendar day.
class DayPlay {
  const DayPlay(this.day, this.seconds);

  /// Local midnight of the day.
  final DateTime day;
  final int seconds;
}

/// A card step the child finished with a low result.
class PracticeItem {
  const PracticeItem({
    required this.cardId,
    required this.step,
    required this.stars,
    this.accuracy,
  });

  final String cardId;
  final StepType step;
  final int stars;
  final double? accuracy;
}

class RecentActivity {
  const RecentActivity({
    required this.activity,
    required this.stars,
    required this.playedAt,
    this.cardId,
    this.step,
    this.gameId,
  });

  final ActivityType activity;
  final int stars;
  final DateTime playedAt;
  final String? cardId;
  final StepType? step;
  final String? gameId;
}

/// What a parent sees for one child (FR-PAR-02). Local data only.
class ProgressReport {
  const ProgressReport({
    required this.totalStars,
    required this.stickers,
    required this.cardsTried,
    required this.stepsDone,
    required this.lastDays,
    required this.needsPractice,
    required this.recent,
  });

  final int totalStars;
  final int stickers;

  /// Distinct cards with at least one finished step.
  final int cardsTried;

  /// Number of cards finished per step.
  final Map<StepType, int> stepsDone;

  /// Oldest first; always [reportDays] entries ending today.
  final List<DayPlay> lastDays;
  final List<PracticeItem> needsPractice;
  final List<RecentActivity> recent;

  static const reportDays = 7;

  int get secondsThisWeek => lastDays.fold(0, (a, d) => a + d.seconds);
}

/// Plain rows the builder reads, so it stays free of the database.
class ProgressRow {
  const ProgressRow({
    required this.cardId,
    required this.step,
    required this.bestStars,
    this.bestAccuracy,
  });

  final String cardId;
  final StepType step;
  final int bestStars;
  final double? bestAccuracy;
}

class LogRow {
  const LogRow({
    required this.activity,
    required this.stars,
    required this.durationSec,
    required this.playedAt,
    this.cardId,
    this.step,
    this.gameId,
  });

  final ActivityType activity;
  final int stars;
  final int durationSec;
  final DateTime playedAt;
  final String? cardId;
  final StepType? step;
  final String? gameId;
}

/// Steps where a 1-star result is a sign the child should try again.
const Set<StepType> _practiceSteps = {
  StepType.dotTrace,
  StepType.freeTrace,
  StepType.play,
};

ProgressReport buildProgressReport({
  required List<ProgressRow> progress,
  required List<LogRow> log,
  required int totalStars,
  required int stickers,
  required DateTime now,
  int recentCount = 8,
}) {
  final today = DateTime(now.year, now.month, now.day);
  final days = [
    for (var i = ProgressReport.reportDays - 1; i >= 0; i--)
      today.subtract(Duration(days: i)),
  ];
  final seconds = List.filled(days.length, 0);
  for (final r in log) {
    final local = r.playedAt.toLocal();
    final d = DateTime(local.year, local.month, local.day);
    final i = days.indexWhere((x) => x == d);
    if (i >= 0) seconds[i] += r.durationSec;
  }

  final done = <StepType, int>{};
  for (final p in progress) {
    done[p.step] = (done[p.step] ?? 0) + 1;
  }
  final practice =
      progress
          .where((p) => _practiceSteps.contains(p.step) && p.bestStars <= 1)
          .map(
            (p) => PracticeItem(
              cardId: p.cardId,
              step: p.step,
              stars: p.bestStars,
              accuracy: p.bestAccuracy,
            ),
          )
          .toList()
        ..sort((a, b) => a.cardId.compareTo(b.cardId));

  final recent = [...log]..sort((a, b) => b.playedAt.compareTo(a.playedAt));
  return ProgressReport(
    totalStars: totalStars,
    stickers: stickers,
    cardsTried: {for (final p in progress) p.cardId}.length,
    stepsDone: done,
    lastDays: [
      for (var i = 0; i < days.length; i++) DayPlay(days[i], seconds[i]),
    ],
    needsPractice: practice,
    recent: [
      for (final r in recent.take(recentCount))
        RecentActivity(
          activity: r.activity,
          stars: r.stars,
          playedAt: r.playedAt,
          cardId: r.cardId,
          step: r.step,
          gameId: r.gameId,
        ),
    ],
  );
}
