// The end-to-end flow from docs/TESTING.md (Integration row):
// profile -> trace A -> color A -> game -> reward -> backup -> import,
// on a real device or emulator with the real asset bundle, renderer and
// text-to-speech.
//
//   flutter test integration_test/app_flow_test.dart -d <device>

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/app/app.dart';
import 'package:smart_kids_doodle/app/router.dart';
import 'package:smart_kids_doodle/core/backup/backup_providers.dart';
import 'package:smart_kids_doodle/core/db/app_database.dart';
import 'package:smart_kids_doodle/core/db/db_providers.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/parent_gate/parent_gate_providers.dart';
import 'package:smart_kids_doodle/core/progress/progress_providers.dart';
import 'package:smart_kids_doodle/core/widgets/game_button.dart';
import 'package:smart_kids_doodle/features/coloring/coloring_controller.dart';
import 'package:smart_kids_doodle/features/coloring/coloring_screen.dart';
import 'package:smart_kids_doodle/features/game_host/game_host_controller.dart';
import 'package:smart_kids_doodle/features/home_map/home_map_screen.dart';
import 'package:smart_kids_doodle/features/trace/trace_controller.dart';
import 'package:smart_kids_doodle/features/trace/trace_screen.dart';

import 'support/fake_backup_files.dart';
import 'support/stroke_walk.dart';
import 'support/test_database.dart';
import 'support/wait.dart';

const card = 'latin_A';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('profile -> trace A -> color A -> game -> reward -> backup -> '
      'import', (tester) async {
    final db = openTestDatabase();
    addTearDown(db.close);
    final files = FakeBackupFiles();
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        backupFilesProvider.overrideWithValue(files),
      ],
    );
    addTearDown(container.dispose);
    final router = container.read(routerProvider);

    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const App()),
    );
    await pumpUntilFound(tester, find.byKey(const Key('splash_play')));

    Future<void> tapKey(String key) async {
      final f = find.byKey(Key(key));
      await pumpUntilFound(tester, f);
      await tester.tap(f);
      await tester.pump();
    }

    bool enabled(String key) =>
        tester.widget<GameButton>(find.byKey(Key(key))).onPressed != null;

    Future<void> passGate() async {
      await pumpUntilFound(tester, find.byKey(const Key('gate_prompt')));
      final answer = container.read(parentGateServiceProvider).challenge.answer;
      for (final d in '$answer'.split('')) {
        await tapKey('pad_$d');
      }
      await tapKey('pad_ok');
    }

    // --- Profile: a grown-up adds a child in Parent Zone. ---
    router.go('/gate?next=%2Fparent');
    await passGate();
    await tapKey('add_child');
    await pumpUntilFound(tester, find.byKey(const Key('nickname_field')));
    await tester.enterText(find.byKey(const Key('nickname_field')), 'Mia');
    await tester.pump();
    await tapKey('save_profile');
    final profiles = container.read(profileRepositoryProvider);
    await pumpUntil(
      tester,
      () => find.byKey(const Key('parent_done')).evaluate().isNotEmpty,
    );
    final kids = (await tester.runAsync(profiles.all))!;
    expect(kids.map((k) => k.nickname), ['Mia']);
    final kid = kids.single;
    expect(kid.ageBand, AgeBand.preK);

    // Done -> profile select -> the child's avatar -> home map.
    await tapKey('parent_done');
    await tapKey('profile_${kid.id}');
    await pumpUntilFound(tester, find.byType(HomeMapScreen));
    expect(container.read(activeProfileProvider).value?.id, kid.id);

    // --- Into letter A's hub. ---
    await tapKey('island_abcForest');
    await tapKey('card_$card');
    await pumpUntilFound(tester, find.byKey(const Key('hub_glyph')));
    expect(enabled('step_dotTrace'), isFalse);

    // Meet, then Watch, unlock tracing.
    await tapKey('step_meet');
    await pumpFor(tester, const Duration(seconds: 1));
    await tapKey('next_button');
    await pumpUntilFound(tester, find.byKey(const Key('hub_glyph')));
    await tapKey('step_watch');
    await pumpUntilFound(tester, find.byKey(const Key('watch_canvas')));
    await pumpFor(tester, const Duration(seconds: 6));
    await tapKey('next_button');
    await pumpUntil(
      tester,
      () =>
          find.byKey(const Key('step_dotTrace')).evaluate().isNotEmpty &&
          enabled('step_dotTrace'),
      reason: 'dot trace to unlock',
    );

    // --- Trace A: replay the shipped strokes as finger moves. ---
    await tapKey('step_dotTrace');
    await pumpUntilFound(tester, find.byKey(traceCanvasKey));
    await pumpFor(tester, const Duration(milliseconds: 500));
    final trace = container.read(
      traceControllerProvider(card, TraceMode.dotGuide).notifier,
    );
    final traceOrigin = tester.getTopLeft(find.byKey(traceCanvasKey));
    for (final g in trace.session!.strokes) {
      final gesture = await tester.startGesture(traceOrigin + g.start);
      for (final p in walk(g)) {
        await gesture.moveTo(traceOrigin + p);
      }
      await gesture.up();
      await tester.pump();
    }
    expect(trace.session!.isComplete, isTrue);

    // Reward: three stars, then back to the hub.
    await pumpUntilFound(tester, find.byKey(const Key('reward_star_on')));
    expect(find.byKey(const Key('reward_star_on')), findsNWidgets(3));
    await pumpFor(tester, const Duration(seconds: 1));
    await tapKey('next_button');
    await pumpUntilFound(tester, find.byKey(const Key('hub_glyph')));

    // --- Color A: tap-fill every region. ---
    await pumpUntil(
      tester,
      () => enabled('step_color'),
      reason: 'color to unlock',
    );
    await tapKey('step_color');
    await pumpUntilFound(tester, find.byKey(coloringCanvasKey));
    await pumpFor(tester, const Duration(milliseconds: 500));
    final coloring = container.read(
      coloringControllerProvider('page_$card', card).notifier,
    );
    final geo = coloring.geometry!;
    final colorOrigin = tester.getTopLeft(find.byKey(coloringCanvasKey));
    final fit = geo.fit(tester.getSize(find.byKey(coloringCanvasKey)));
    Offset pointIn(String id) {
      final r = geo.regions.firstWhere((r) => r.id == id);
      for (var y = r.bounds.top; y <= r.bounds.bottom; y += 6) {
        for (var x = r.bounds.left; x <= r.bounds.right; x += 6) {
          if (geo.hit(Offset(x, y)) == id) {
            return colorOrigin + fit.toCanvas(Offset(x, y));
          }
        }
      }
      throw StateError('no tappable point in $id');
    }

    for (final (i, region) in geo.regions.indexed) {
      await tapKey('swatch_${i % 12}');
      await tester.tapAt(pointIn(region.id));
      await pumpFor(tester, const Duration(milliseconds: 400));
    }
    expect(coloring.session!.isComplete, isTrue);
    await pumpUntilFound(tester, find.byKey(const Key('reward_star_on')));
    await pumpFor(tester, const Duration(seconds: 1));
    await tapKey('next_button');
    await pumpUntilFound(tester, find.byKey(const Key('hub_glyph')));

    // --- Game: the Play step (letter to picture for A) to the end. ---
    await pumpUntil(tester, () => enabled('step_play'), reason: 'play');
    await tapKey('step_play');
    final game = gameHostControllerProvider(card);
    await pumpUntil(
      tester,
      () => container.read(game.notifier).wordPicture != null,
      reason: 'first game round',
    );
    final host = container.read(game.notifier);
    expect(host.gameId, 'letter_picture');
    // The reward replaces the game screen and disposes its provider, so
    // `done` can read false again: the reward on screen ends the game too.
    bool over() =>
        find.byKey(const Key('reward_star_on')).evaluate().isNotEmpty ||
        container.read(game).done;
    while (!over()) {
      await pumpUntil(
        tester,
        () =>
            container.read(game).done ||
            (host.wordPicture != null && !host.wordPicture!.isComplete),
        reason: 'next round',
      );
      if (over()) break;
      await tapKey('word_choice_${host.wordPicture!.answerIndex}');
      await pumpFor(tester, const Duration(milliseconds: 300));
    }

    // --- Reward for the game. ---
    await pumpUntilFound(tester, find.byKey(const Key('reward_star_on')));
    final stars = (await tester.runAsync(
      () => container.read(progressServiceProvider).stepStars(kid.id, card),
    ))!;
    expect(
      stars.keys,
      containsAll(<StepType>[
        StepType.meet,
        StepType.watch,
        StepType.dotTrace,
        StepType.color,
        StepType.play,
      ]),
    );
    expect(stars[StepType.play], 3);
    await pumpFor(tester, const Duration(seconds: 1));
    await tapKey('next_button');
    await pumpUntilFound(tester, find.byKey(const Key('hub_glyph')));

    // --- Backup, then import into a wiped database. ---
    final before = (await tester.runAsync(
      () => db.select(db.cardProgress).get(),
    ))!;
    final rewardsBefore = (await tester.runAsync(
      () => db.select(db.rewards).get(),
    ))!;
    expect(before, isNotEmpty);

    router.go('/gate?next=%2Fparent%2Fbackup');
    await passGate();
    await tapKey('backup_export');
    await pumpUntil(tester, () => files.saved != null, reason: 'export');
    expect(files.savedName, endsWith('.zip'));

    // As if on a new device: the progress is gone.
    await tester.runAsync(() async {
      await db.delete(db.cardProgress).go();
      await db.delete(db.rewards).go();
    });

    await tapKey('backup_import');
    await tapKey('confirm_restore');
    await pumpUntil(
      tester,
      () => find.textContaining('Restored 1 child').evaluate().isNotEmpty,
      reason: 'restore message',
    );
    final after = (await tester.runAsync(
      () => db.select(db.cardProgress).get(),
    ))!;
    final rewardsAfter = (await tester.runAsync(
      () => db.select(db.rewards).get(),
    ))!;
    String key(CardProgressData r) => '${r.cardId}/${r.step}/${r.bestStars}';
    expect(after.map(key).toSet(), before.map(key).toSet());
    expect(rewardsAfter, hasLength(rewardsBefore.length));
    final restored = (await tester.runAsync(profiles.all))!;
    expect(restored.single.nickname, 'Mia');
  });
}
