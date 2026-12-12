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
import 'package:smart_kids_doodle/core/drag_game/drag_board.dart';
import 'package:smart_kids_doodle/core/games/game_demo.dart';
import 'package:smart_kids_doodle/core/progress/progress_providers.dart';
import 'package:smart_kids_doodle/features/game_host/game_host_controller.dart';
import 'package:smart_kids_doodle/features/game_host/widgets/drag_board_view.dart';
import 'package:smart_kids_doodle/features/game_host/widgets/game_demo_overlay.dart';
import 'package:smart_kids_doodle/features/game_host/widgets/memory_board_view.dart';

import '../../core/content/content_repository_test.dart' show DiskPackAssets;
import '../child_flow/child_flow_test.dart' show FakeAudio, settle;
import 'game_host_test.dart' show playedBefore;

/// The demo hand and the idle re-prompt in games (ADR-070, UX audit
/// 2026-12 Major 9).
void main() {
  Future<(GameHostController, FakeAudio)> open(
    WidgetTester tester, {
    required String card,
    required String game,
    AgeBand band = AgeBand.preK,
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
          .create(nickname: 'Kid', avatar: 'fox', ageBand: band),
    ))!;
    await tester.runAsync(() async {
      await container.read(activeProfileProvider.notifier).select(child);
      await playedBefore(db, child.id, card, repo, game);
    });
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const App()),
    );
    container.read(routerProvider).go('/card/$card/play');
    await settle(tester);
    // Leave the game at the end, so no idle timer outlives the test.
    addTearDown(() => container.read(routerProvider).go('/'));
    return (container.read(gameHostControllerProvider(card).notifier), audio);
  }

  final hand = find.byKey(gameDemoHandKey);

  /// Waits [d] of fake time in small steps, so the demo animates.
  Future<void> wait(WidgetTester tester, Duration d) async {
    var left = d;
    const step = Duration(milliseconds: 100);
    while (left > Duration.zero) {
      final s = left < step ? left : step;
      await tester.pump(s);
      left -= s;
    }
  }

  Future<void> idleChecks(
    WidgetTester tester,
    GameHostController c,
    FakeAudio audio, {
    required Offset quietSpot,
    required String instruction,
  }) async {
    // A touch stops the hand at once (here on an empty spot).
    await tester.tapAt(quietSpot);
    await tester.pump();
    expect(c.demo.value, isNull);
    expect(hand, findsNothing);
    final said = audio.spoken.length;

    // 5 s with no touch (as the trace idle hint): the instruction again,
    // and the hand again.
    await wait(tester, const Duration(milliseconds: 4900));
    expect(audio.spoken, hasLength(said), reason: 'not before 5 s');
    expect(c.demo.value, isNull);
    await wait(tester, const Duration(milliseconds: 200));
    expect(audio.spoken, hasLength(said + 1));
    expect(audio.spoken.last, instruction);
    expect(c.demo.value, isNotNull);
    expect(hand, findsOneWidget);

    // Backs off: 8 s later, then 15 s later, then quiet.
    await wait(tester, const Duration(milliseconds: 7800));
    expect(audio.spoken, hasLength(said + 1));
    await wait(tester, const Duration(milliseconds: 200));
    expect(audio.spoken, hasLength(said + 2));
    expect(audio.spoken.last, instruction);
    await wait(tester, const Duration(milliseconds: 14800));
    expect(audio.spoken, hasLength(said + 2));
    await wait(tester, const Duration(milliseconds: 200));
    expect(audio.spoken, hasLength(said + 3));
    await wait(tester, const Duration(seconds: 60));
    expect(audio.spoken, hasLength(said + 3), reason: 'never nags');
    expect(hand, findsNothing);

    // A touch wakes it: 5 s later it asks again.
    await tester.tapAt(quietSpot);
    await wait(tester, const Duration(milliseconds: 5100));
    expect(audio.spoken, hasLength(said + 4));
    expect(audio.spoken.last, instruction);
  }

  testWidgets('drag game: the hand carries the right piece part way on the '
      'first round, stops on touch, and the idle re-prompt backs off', (
    tester,
  ) async {
    final (c, audio) = await open(
      tester,
      card: 'shapes_circle',
      game: 'shape_sorter',
    );
    expect(find.byKey(dragBoardKey), findsOneWidget);
    const instruction = 'Drag each shape into its hole!';
    expect(audio.spoken.first, instruction);

    // First round: the hand shows the drag.
    final run = c.demo.value!;
    final move = run.move as DragDemo;
    final spec = c.round!.spec;
    final piece = spec.pieces.firstWhere((p) => p.id == move.pieceId);
    final target = spec.targets.firstWhere((t) => t.center == move.to);
    expect(spec.matches(piece, target), isTrue);
    expect(hand, findsOneWidget);
    // Mid-way the piece is carried, but never placed.
    expect(c.demoCarry?.pieceId, piece.id);
    await wait(tester, const Duration(seconds: 3));
    expect(c.board!.isPlaced(piece), isFalse);
    expect(c.demo.value, isNull, reason: 'shown once');
    expect(hand, findsNothing);

    final origin = tester.getTopLeft(find.byKey(dragBoardKey));
    await idleChecks(
      tester,
      c,
      audio,
      quietSpot: origin + const Offset(6, 6),
      instruction: instruction,
    );
  });

  testWidgets('drag game: a touch on the board during the demo stops it', (
    tester,
  ) async {
    final (c, _) = await open(
      tester,
      card: 'shapes_circle',
      game: 'shape_sorter',
    );
    expect(hand, findsOneWidget);
    final origin = tester.getTopLeft(find.byKey(dragBoardKey));
    final piece = c.round!.spec.pieces.first;
    final g = await tester.startGesture(origin + piece.home);
    await tester.pump();
    expect(c.demo.value, isNull);
    expect(c.demoCarry, isNull);
    expect(hand, findsNothing);
    await g.up();
  });

  for (final band in [AgeBand.preK, AgeBand.toddler]) {
    testWidgets('drag game: the second round shows the hand only for 2–3 '
        '(${band.name})', (tester) async {
      final (c, _) = await open(
        tester,
        card: 'shapes_circle',
        game: 'shape_sorter',
        band: band,
      );
      Offset at(Offset local) => tester
          .renderObject<RenderBox>(find.byKey(dragBoardKey))
          .localToGlobal(local);
      final spec = c.round!.spec;
      final board = c.board!;
      for (final p in spec.pieces) {
        final t = spec.targets.firstWhere((t) => spec.matches(p, t));
        final g = await tester.startGesture(at(p.home));
        await g.moveTo(at(t.center + const Offset(0, DragBoard.liftOffset)));
        await g.up();
        await tester.pump();
      }
      expect(board.isComplete, isTrue);
      await tester.pump(GameHostController.nextRoundDelay);
      await tester.pump();
      expect(c.session!.roundIndex, 1);
      if (band == AgeBand.toddler) {
        expect(c.demo.value, isNotNull);
      } else {
        expect(c.demo.value, isNull);
      }
    });
  }

  testWidgets('no prompt while a dialog is up or the app is in the '
      'background', (tester) async {
    final (c, audio) = await open(
      tester,
      card: 'shapes_circle',
      game: 'shape_sorter',
    );
    final origin = tester.getTopLeft(find.byKey(dragBoardKey));
    await tester.tapAt(origin + const Offset(6, 6));
    await tester.pump();
    final said = audio.spoken.length;

    unawaitedDialog(tester);
    await tester.pump();
    await tester.pump();
    await wait(tester, const Duration(seconds: 40));
    expect(audio.spoken, hasLength(said));
    Navigator.of(tester.element(find.byKey(dragBoardKey))).pop();
    await tester.pump();
    await tester.pump();
    await wait(tester, const Duration(milliseconds: 5100));
    expect(audio.spoken, hasLength(said + 1));

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    await wait(tester, const Duration(seconds: 40));
    expect(audio.spoken, hasLength(said + 1));
    expect(c.demo.value, isNull);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    // Back in view, the wait goes on where it was: the second prompt
    // comes 8 s later (no touch in between).
    await wait(tester, const Duration(milliseconds: 7900));
    expect(audio.spoken, hasLength(said + 1));
    await wait(tester, const Duration(milliseconds: 200));
    expect(audio.spoken, hasLength(said + 2));
  });

  testWidgets('tap game: the hand presses a card face down without turning '
      'it, stops on touch, and the idle re-prompt backs off', (tester) async {
    final (c, audio) = await open(
      tester,
      card: 'latin_X',
      game: 'memory_cards',
    );
    expect(find.byKey(memoryBoardKey), findsOneWidget);
    const instruction = 'Tap two cards. Find the ones that match!';
    expect(audio.spoken.first, instruction);

    final m = c.memory!;
    final move = c.demo.value!.move as TapDemo;
    expect(move.at, m.cards.first.center);
    expect(hand, findsOneWidget);
    await wait(tester, const Duration(seconds: 2));
    expect(m.open, isEmpty, reason: 'the demo never turns a card');
    expect(hand, findsNothing);

    // A spot between the board's corner and the first card.
    final origin = tester.getTopLeft(find.byKey(memoryBoardKey));
    await idleChecks(
      tester,
      c,
      audio,
      quietSpot: origin + const Offset(4, 4),
      instruction: instruction,
    );
  });
}

/// Opens a plain dialog over the game, as the parent gate would.
void unawaitedDialog(WidgetTester tester) {
  showDialog<void>(
    context: tester.element(find.byKey(dragBoardKey)),
    builder: (_) => const SizedBox(width: 10, height: 10),
  ).ignore();
}
