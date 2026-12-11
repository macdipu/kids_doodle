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
import 'package:smart_kids_doodle/core/tracing/memory_trace.dart';
import 'package:smart_kids_doodle/core/widgets/game_button.dart';
import 'package:smart_kids_doodle/features/trace/trace_controller.dart';
import 'package:smart_kids_doodle/features/trace/trace_screen.dart';

import '../../core/content/content_repository_test.dart' show DiskPackAssets;
import '../../core/tracing/trace_helpers.dart';
import '../child_flow/child_flow_test.dart' show FakeAudio, settle;

Duration _seconds(double s) => Duration(milliseconds: (s * 1000).round());

void main() {
  testWidgets('memory trace: show, hide, 1 s hint, then the result is saved', (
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
    container.read(routerProvider).go('/card/latin_A/trace?mode=memory');
    await settle(tester, rounds: 3);

    final provider = traceControllerProvider('latin_A', TraceMode.memory);
    final ctrl = container.read(provider.notifier);
    final memory = ctrl.memory!;
    bool hintEnabled() =>
        tester.widget<GameButton>(find.byKey(memoryHintKey)).onPressed != null;

    // The letter is shown and written by the hand; the hint waits.
    expect(container.read(provider).memoryIntro, isTrue);
    expect(memory.guideVisible, isTrue);
    expect(memory.introFrame, isNotNull);
    expect(hintEnabled(), isFalse);

    // A touch during the show draws nothing.
    var origin = tester.getTopLeft(find.byKey(traceCanvasKey));
    final first = ctrl.session!.strokes.first;
    final early = await tester.startGesture(origin + first.start);
    for (final p in walk(first).take(10)) {
      await early.moveTo(origin + p);
    }
    await early.up();
    expect(ctrl.session!.ink.first, isEmpty);

    // Then it hides and the board is blank.
    await tester.pump(_seconds(memory.introSeconds + 0.1));
    expect(container.read(provider).memoryIntro, isFalse);
    expect(memory.guideVisible, isFalse);
    expect(hintEnabled(), isTrue);

    // The hint flashes the guide for one second, then hides it.
    await tester.tap(find.byKey(memoryHintKey));
    await tester.pump();
    expect(container.read(provider).memoryHint, isTrue);
    expect(memory.guideVisible, isTrue);
    await tester.pump(_seconds(MemoryTrace.hintSeconds - 0.1));
    expect(memory.guideVisible, isTrue);
    await tester.pump(const Duration(milliseconds: 150));
    expect(container.read(provider).memoryHint, isFalse);
    expect(memory.guideVisible, isFalse);

    // Writing the letter from memory finishes it and goes to the reward.
    // Measured again now the page transition has finished. The hand drifts
    // 20 px either side: inside the memory tolerance (8 % of glyph height
    // for 4-6), outside the guided 5 %.
    origin = tester.getTopLeft(find.byKey(traceCanvasKey));
    for (final g in ctrl.session!.strokes) {
      final gesture = await tester.startGesture(origin + g.start);
      for (final p in walk(g, wobble: (i) => i.isEven ? 20 : -20)) {
        await gesture.moveTo(origin + p);
      }
      await gesture.up();
      await tester.pump();
    }
    await settle(tester, rounds: 10);
    expect(find.byKey(const Key('reward_star_on')), findsNWidgets(3));

    // Recorded through the completion path as free trace (ADR-050).
    final rows = (await tester.runAsync(
      () => db.select(db.cardProgress).get(),
    ))!;
    expect(rows, hasLength(1));
    expect(rows.single.cardId, 'latin_A');
    expect(rows.single.step, StepType.freeTrace.name);
    expect(rows.single.bestStars, 3);
    final log = (await tester.runAsync(() => db.select(db.activityLog).get()))!;
    expect(log.single.activity, ActivityType.trace.name);

    // The reward offers another go from memory.
    await tester.tap(find.byKey(const Key('memory_trace_button')));
    await settle(tester, rounds: 3);
    expect(find.byKey(memoryHintKey), findsOneWidget);
  });
}
