// The hub never leaves a child stuck (UX audit 2026-12, FR-HOME-04): a tap
// on a locked step says to do the one with the hand first, and once every
// step is done a Next arrow goes on to the next letter.
import 'package:drift/drift.dart' show Value;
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

import '../../core/content/content_repository_test.dart' show DiskPackAssets;
import '../child_flow/child_flow_test.dart' show FakeAudio, settle;

void main() {
  Future<(ProviderContainer, AppDatabase, FakeAudio, String)> open(
    WidgetTester tester, {
    Set<StepType> done = const {},
  }) async {
    late ContentRepository repo;
    await tester.runAsync(() async {
      repo = await ContentRepository.load(DiskPackAssets());
    });
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final audio = FakeAudio();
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
          .create(nickname: 'Kid', avatar: 'fox', ageBand: AgeBand.preK),
    ))!;
    await tester.runAsync(() async {
      await container.read(activeProfileProvider.notifier).select(child);
      for (final s in done) {
        await db
            .into(db.cardProgress)
            .insert(
              CardProgressCompanion.insert(
                profileId: child.id,
                cardId: 'latin_A',
                step: s.name,
                bestStars: const Value(3),
                updatedAt: 0,
              ),
            );
      }
    });
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const App()),
    );
    container.read(routerProvider).go('/card/latin_A');
    await settle(tester);
    return (container, db, audio, child.id);
  }

  testWidgets('a tap on a locked step says to do the hand one first', (
    tester,
  ) async {
    final (_, _, audio, _) = await open(tester);
    expect(find.byKey(const Key('next_button')), findsNothing);
    await tester.tap(find.byKey(const Key('step_color')));
    await tester.pump();
    expect(audio.spoken.last, 'Not yet! Tap the one with the hand first.');
    // Still on the hub.
    expect(find.byKey(const Key('hub_glyph')), findsOneWidget);
  });

  testWidgets('every step done: Next goes on to B', (tester) async {
    final (container, _, _, _) = await open(
      tester,
      done: {
        StepType.meet,
        StepType.watch,
        StepType.dotTrace,
        StepType.color,
        StepType.play,
      },
    );
    expect(find.byKey(const Key('next_button')), findsOneWidget);
    await tester.tap(find.byKey(const Key('next_button')));
    await settle(tester);
    expect(
      container.read(routerProvider).routeInformationProvider.value.uri.path,
      '/card/latin_B',
    );
  });
}
