import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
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

Future<void> traceAndSave(
  WidgetTester tester,
  String cardId, {
  int letters = 1,
}) async {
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
    ],
  );
  addTearDown(container.dispose);
  await container.read(contentRepositoryProvider.future);

  final child = await tester.runAsync(
    () => container
        .read(profileRepositoryProvider)
        .create(nickname: 'Buddy', avatar: 'fox', ageBand: AgeBand.preK),
  );
  await tester.runAsync(
    () => container.read(activeProfileProvider.notifier).select(child!),
  );

  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) =>
            TraceScreen(cardId: cardId, mode: TraceMode.dotGuide),
      ),
      GoRoute(
        path: '/reward',
        builder: (_, _) => const SizedBox(key: Key('reward_stub')),
      ),
    ],
  );
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  await tester.pumpAndSettle();

  final ctrl = container.read(
    traceControllerProvider(cardId, TraceMode.dotGuide).notifier,
  );
  final origin = tester.getTopLeft(find.byKey(traceCanvasKey));
  // A word shows its letters above the board.
  expect(
    find.byKey(const Key('word_letter_2')),
    letters > 2 ? findsOneWidget : findsNothing,
  );
  for (var letter = 0; letter < letters; letter++) {
    expect(ctrl.state.letterIndex, letter);
    for (final g in ctrl.session!.strokes) {
      final gesture = await tester.startGesture(origin + g.start);
      for (final p in walk(g)) {
        await gesture.moveTo(origin + p);
      }
      await gesture.up();
      await tester.pump();
    }
    if (letter < letters - 1) {
      // Not done yet: the next letter of the word comes up.
      expect(find.byKey(const Key('reward_stub')), findsNothing);
      await tester.pump(TraceController.letterPause);
      await tester.pump();
    }
  }

  // Give the save a moment, then the screen moves on to the reward.
  for (var i = 0; i < 6; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
  expect(find.byKey(const Key('reward_stub')), findsOneWidget);

  final rows = (await tester.runAsync(() async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    return await db.select(db.cardProgress).get();
  }))!;
  expect(rows, hasLength(1));
  expect(rows.single.profileId, child!.id);
  expect(rows.single.cardId, cardId);
  expect(rows.single.step, StepType.dotTrace.name);
  expect(rows.single.bestStars, 3);
  expect(
    (await tester.runAsync(() => db.select(db.rewards).get()))!
        .single
        .totalStars,
    3,
  );
}

void main() {
  testWidgets('finishing a trace saves progress for the active child', (
    tester,
  ) async {
    await traceAndSave(tester, 'latin_A');
  });

  testWidgets('a word is traced letter by letter, then saved once', (
    tester,
  ) async {
    await traceAndSave(tester, 'words_cat', letters: 3);
  });
}
