import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/app/app.dart';
import 'package:smart_kids_doodle/app/router.dart';
import 'package:smart_kids_doodle/core/audio/audio_providers.dart';
import 'package:smart_kids_doodle/core/content/content_providers.dart';
import 'package:smart_kids_doodle/core/content/content_repository.dart';
import 'package:smart_kids_doodle/core/db/app_database.dart';
import 'package:smart_kids_doodle/core/db/db_providers.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/progress/progress_providers.dart';
import 'package:smart_kids_doodle/features/activity_picker/activity_journey.dart';
import 'package:smart_kids_doodle/features/meet/meet_screen.dart';

import '../../core/content/content_repository_test.dart' show DiskPackAssets;
import '../child_flow/child_flow_test.dart' show FakeAudio, settle;

void main() {
  testWidgets('activity first: meet A, then the same activity on B', (
    tester,
  ) async {
    late ContentRepository repo;
    await tester.runAsync(() async {
      repo = await ContentRepository.load(DiskPackAssets());
    });
    final audio = FakeAudio();
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        contentRepositoryProvider.overrideWith((ref) => repo),
        audioServiceProvider.overrideWithValue(audio),
      ],
    );
    addTearDown(container.dispose);
    await container.read(contentRepositoryProvider.future);
    final child = (await tester.runAsync(
      () => container
          .read(profileRepositoryProvider)
          .create(nickname: 'Kid', avatar: 'fox', ageBand: AgeBand.kinder),
    ))!;
    await tester.runAsync(
      () => container.read(activeProfileProvider.notifier).select(child),
    );

    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const App()),
    );
    container.read(routerProvider).go('/home');
    await settle(tester);

    // With numbers the home map has five tiles; the activities tile may sit
    // below the fold.
    await tester.ensureVisible(find.byKey(const Key('island_activities')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('island_activities')));
    await settle(tester);
    // The menu says what to do on entry (UX audit minor 11).
    expect(audio.spoken, contains('What shall we do? Pick one!'));
    // Every activity is open: no locks on this path.
    for (final s in StepType.values) {
      expect(find.byKey(Key('activity_${s.name}')), findsOneWidget);
    }
    await tester.tap(find.byKey(const Key('activity_meet')));
    await settle(tester);

    expect(find.byKey(const Key('activity_badge')), findsOneWidget);
    // So does the picker.
    expect(audio.spoken.last, 'Which one? Tap it to start!');
    expect(find.byKey(const Key('pick_latin_Z')), findsOneWidget);
    await tester.tap(find.byKey(const Key('pick_latin_A')));
    await settle(tester);
    expect(container.read(activityJourneyProvider), StepType.meet);
    expect(
      tester.widget<MeetScreen>(find.byType(MeetScreen)).cardId,
      'latin_A',
    );

    // Finishing A goes straight to Meet for B, not to A's hub.
    await tester.tap(find.byKey(const Key('next_button')));
    await settle(tester);
    expect(
      tester.widget<MeetScreen>(find.byType(MeetScreen)).cardId,
      'latin_B',
    );
    expect(find.byKey(const Key('hub_glyph')), findsNothing);
  });
}
