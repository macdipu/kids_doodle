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
import 'package:smart_kids_doodle/features/trace/trace_controller.dart';
import 'package:smart_kids_doodle/features/trace/trace_screen.dart';

import '../../core/content/content_repository_test.dart' show DiskPackAssets;
import '../../core/tracing/trace_helpers.dart';
import '../child_flow/child_flow_test.dart' show FakeAudio, settle;

void main() {
  testWidgets('free trace -> reward with a sticker -> sticker book', (
    tester,
  ) async {
    late ContentRepository repo;
    await tester.runAsync(() async {
      repo = await ContentRepository.load(DiskPackAssets());
    });
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        contentRepositoryProvider.overrideWith((ref) => repo),
        audioServiceProvider.overrideWithValue(FakeAudio()),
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
    container.read(routerProvider).go('/card/latin_A/trace?mode=free');
    await settle(tester, rounds: 3);

    // Trace every stroke of A by hand.
    final ctrl = container.read(
      traceControllerProvider('latin_A', TraceMode.free).notifier,
    );
    final origin = tester.getTopLeft(find.byKey(traceCanvasKey));
    for (final g in ctrl.session!.strokes) {
      final gesture = await tester.startGesture(origin + g.start);
      for (final p in walk(g)) {
        await gesture.moveTo(origin + p);
      }
      await gesture.up();
      await tester.pump();
    }
    await settle(tester, rounds: 10);

    // Reward: three stars lit and the new sticker revealed.
    expect(find.byKey(const Key('reward_star_on')), findsNWidgets(3));
    expect(find.byKey(const Key('reward_sticker')), findsOneWidget);
    // A 4-6 child may also write it from memory (FR-TRC-06); optional.
    expect(find.byKey(const Key('memory_trace_button')), findsOneWidget);

    // Next goes back to the hub; the sticker book shows it earned.
    await tester.tap(find.byKey(const Key('next_button')));
    await settle(tester);
    expect(find.byKey(const Key('hub_glyph')), findsOneWidget);

    container.read(routerProvider).go('/stickers');
    await settle(tester);
    expect(find.byKey(const Key('sticker_latin_A')), findsOneWidget);
    expect(find.byKey(const Key('sticker_locked_latin_B')), findsOneWidget);
    expect(tester.widget<Text>(find.byKey(const Key('total_stars'))).data, '3');
  });

  testWidgets('reward screen with nothing to celebrate returns home', (
    tester,
  ) async {
    late ContentRepository repo;
    await tester.runAsync(() async {
      repo = await ContentRepository.load(DiskPackAssets());
    });
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        contentRepositoryProvider.overrideWith((ref) => repo),
        audioServiceProvider.overrideWithValue(FakeAudio()),
      ],
    );
    addTearDown(container.dispose);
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
    container.read(routerProvider).go('/reward');
    await settle(tester, rounds: 4);
    expect(find.byKey(const Key('island_abcForest')), findsOneWidget);
  });
}
