import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/content/content_providers.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/progress/progress_providers.dart';
import 'package:smart_kids_doodle/core/progress/progress_report.dart';

const _stepNames = <StepType, String>{
  StepType.meet: 'Meet',
  StepType.watch: 'Watch',
  StepType.dotTrace: 'Dot trace',
  StepType.freeTrace: 'Free trace',
  StepType.color: 'Color',
  StepType.play: 'Play',
};

const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

/// Parent-facing progress report for one child (FR-PAR-02). Text is allowed
/// here. All data comes from this device.
class ProgressReportScreen extends ConsumerWidget {
  const ProgressReportScreen({required this.profileId, super.key});

  final String profileId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = (ref.watch(profilesProvider).value ?? const [])
        .where((p) => p.id == profileId)
        .firstOrNull
        ?.nickname;
    final report = ref.watch(progressReportProvider(profileId));
    final repo = ref.watch(contentRepositoryProvider).value;
    String cardName(String? id) =>
        (id == null ? null : repo?.card(id)?.display) ?? '-';

    return Scaffold(
      appBar: AppBar(
        title: Text(name == null ? 'Progress' : '$name: progress'),
        leading: IconButton(
          key: const Key('report_back'),
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.go('/parent/child/$profileId'),
        ),
      ),
      body: report.when(
        loading: () => const SizedBox.shrink(),
        error: (_, _) => const Center(child: Text('Could not load progress.')),
        data: (r) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _Stat('Stars', '${r.totalStars}', Icons.star_rounded),
                _Stat('Stickers', '${r.stickers}', Icons.emoji_events_rounded),
                _Stat('Cards tried', '${r.cardsTried}', Icons.abc_rounded),
                _Stat(
                  'This week',
                  _minutes(r.secondsThisWeek),
                  Icons.schedule_rounded,
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text('Last 7 days', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            _WeekBars(days: r.lastDays),
            const SizedBox(height: 24),
            Text(
              'Steps finished',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            for (final s in StepType.values)
              ListTile(
                key: Key('done_${s.name}'),
                dense: true,
                title: Text(_stepNames[s]!),
                trailing: Text('${r.stepsDone[s] ?? 0} cards'),
              ),
            const SizedBox(height: 16),
            Text(
              'Could use more practice',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (r.needsPractice.isEmpty)
              const ListTile(
                dense: true,
                title: Text('Nothing yet. Keep playing!'),
              ),
            for (final p in r.needsPractice)
              ListTile(
                key: Key('practice_${p.cardId}_${p.step.name}'),
                dense: true,
                title: Text('${cardName(p.cardId)}: ${_stepNames[p.step]}'),
                trailing: Text(
                  p.accuracy == null
                      ? '${p.stars} star'
                      : '${p.accuracy!.round()}% accurate',
                ),
              ),
            const SizedBox(height: 16),
            Text('Recent', style: Theme.of(context).textTheme.titleMedium),
            if (r.recent.isEmpty)
              const ListTile(dense: true, title: Text('No activity yet.')),
            for (final a in r.recent)
              ListTile(
                dense: true,
                title: Text(
                  '${cardName(a.cardId)}: ${_stepNames[a.step] ?? a.activity.name}',
                ),
                subtitle: Text(_when(a.playedAt)),
                trailing: Text('${a.stars} star${a.stars == 1 ? '' : 's'}'),
              ),
          ],
        ),
      ),
    );
  }

  static String _minutes(int seconds) {
    if (seconds < 60) return '${seconds}s';
    return '${(seconds / 60).round()} min';
  }

  static String _when(DateTime t) {
    final l = t.toLocal();
    final hh = l.hour.toString().padLeft(2, '0');
    final mm = l.minute.toString().padLeft(2, '0');
    return '${l.year}-${l.month.toString().padLeft(2, '0')}-'
        '${l.day.toString().padLeft(2, '0')} $hh:$mm';
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.label, this.value, this.icon);

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 150,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: const Color(0xFFFFB300)),
              const SizedBox(height: 4),
              Text(
                value,
                key: Key('stat_$label'),
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              Text(label),
            ],
          ),
        ),
      ),
    );
  }
}

class _WeekBars extends StatelessWidget {
  const _WeekBars({required this.days});

  final List<DayPlay> days;

  @override
  Widget build(BuildContext context) {
    final max = days.fold<int>(1, (m, d) => d.seconds > m ? d.seconds : m);
    return SizedBox(
      height: 120,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final d in days)
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    d.seconds == 0 ? '' : '${(d.seconds / 60).ceil()}',
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                  Container(
                    height: 4 + 70 * d.seconds / max,
                    margin: const EdgeInsets.symmetric(horizontal: 6),
                    decoration: BoxDecoration(
                      color: d.seconds == 0
                          ? const Color(0xFFCFD8DC)
                          : const Color(0xFF1E88E5),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _weekdays[d.day.weekday - 1],
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
