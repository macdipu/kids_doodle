import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/domain/profile_models.dart';
import 'package:smart_kids_doodle/core/progress/progress_providers.dart';
import 'package:smart_kids_doodle/core/progress/progress_report.dart';
import 'package:smart_kids_doodle/features/parent_zone/progress_report_screen.dart';

void main() {
  testWidgets('shows totals, weekly minutes and practice items', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final kid = ChildProfile(
      id: 'p1',
      nickname: 'Mia',
      avatar: 'fox',
      ageBand: AgeBand.preK,
      createdAt: DateTime.utc(2026),
    );
    final today = DateTime(2026, 12, 10);
    final report = ProgressReport(
      totalStars: 12,
      stickers: 3,
      cardsTried: 4,
      stepsDone: const {StepType.meet: 4, StepType.freeTrace: 2},
      lastDays: [
        for (var i = 6; i >= 0; i--)
          DayPlay(today.subtract(Duration(days: i)), i == 0 ? 600 : 0),
      ],
      needsPractice: const [
        PracticeItem(
          cardId: 'latin_B',
          step: StepType.dotTrace,
          stars: 1,
          accuracy: 52,
        ),
      ],
      recent: const [],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          profilesProvider.overrideWith((ref) => Stream.value([kid])),
          progressReportProvider('p1').overrideWith((ref) async => report),
        ],
        child: const MaterialApp(home: ProgressReportScreen(profileId: 'p1')),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.text('Mia: progress'), findsOneWidget);
    expect(find.byKey(const Key('stat_Stars')), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    expect(find.text('10 min'), findsOneWidget);
    expect(find.text('4 cards'), findsWidgets);
    expect(find.byKey(const Key('practice_latin_B_dotTrace')), findsOneWidget);
    expect(find.text('52% accurate'), findsOneWidget);
    expect(find.text('No activity yet.'), findsOneWidget);
  });
}
