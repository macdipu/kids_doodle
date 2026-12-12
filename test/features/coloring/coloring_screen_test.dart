import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/audio/audio_providers.dart';
import 'package:smart_kids_doodle/core/coloring/coloring_document.dart';
import 'package:smart_kids_doodle/core/coloring/palette.dart';
import 'package:smart_kids_doodle/core/coloring/reveal_mask.dart';
import 'package:smart_kids_doodle/core/content/content_providers.dart';
import 'package:smart_kids_doodle/core/content/content_repository.dart';
import 'package:smart_kids_doodle/core/db/app_database.dart';
import 'package:smart_kids_doodle/core/db/db_providers.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/progress/progress_providers.dart';
import 'package:smart_kids_doodle/core/widgets/game_button.dart';
import 'package:smart_kids_doodle/features/coloring/coloring_controller.dart';
import 'package:smart_kids_doodle/features/coloring/coloring_screen.dart';
import 'package:smart_kids_doodle/features/coloring/coloring_state.dart';

import '../../core/content/content_repository_test.dart' show DiskPackAssets;
import '../child_flow/child_flow_test.dart' show FakeAudio, settle;

void main() {
  testWidgets('tap-fill A: colours, undo, clear, completion and reward', (
    tester,
  ) async {
    final (:container, :db, :audio, :ctrl, :pointIn) = await _open(tester);
    final session = ctrl.session!;

    // The page says what to do on entry (UX audit 2026-12, FR-COL-01).
    expect(
      audio.spoken.first,
      'Pick a color, then tap the picture to fill it!',
    );

    // Picking a colour speaks its name.
    await tester.tap(find.byKey(const Key('swatch_3')));
    await tester.pump();
    expect(audio.spoken, contains('Green'));

    // Tap the first region green.
    await tester.tapAt(pointIn('r1'));
    await tester.pump();
    // The new colour spreads from the finger (FR-COL-01).
    expect(ctrl.ripple?.regionId, 'r1');
    expect(ctrl.ripple?.previous, isNull);
    await tester.pump(const Duration(milliseconds: 125));
    await tester.pump(const Duration(milliseconds: 200));
    expect(
      (session.document.fills['r1']! as SolidFill).color,
      kidPalette[3].color,
    );
    expect(session.isComplete, isFalse);

    // Undo takes it back.
    await tester.tap(find.byKey(const Key('undo_button')));
    await tester.pump();
    expect(session.document.fills, isEmpty);
    expect(
      tester.widget<GameButton>(find.byKey(const Key('undo_button'))).onPressed,
      isNull,
    );

    // Clear asks with a picture; the cross keeps the work, the tick clears.
    await tester.tapAt(pointIn('r1'));
    await tester.pump();
    await tester.tap(find.byKey(const Key('clear_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm_no')));
    await tester.pumpAndSettle();
    expect(session.document.filledCount, 1);
    await tester.tap(find.byKey(const Key('clear_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm_yes')));
    await tester.pumpAndSettle();
    expect(session.document.fills, isEmpty);

    // Fill every region: the page completes and the child is rewarded.
    // (The A page has the letter, an apple, its leaf and a star: one fill
    // does not finish it, UX audit Minor 15.)
    await tester.tapAt(pointIn('r1'));
    await tester.tap(find.byKey(const Key('swatch_4')));
    for (final id in ['r2', 'r3']) {
      await tester.tapAt(pointIn(id));
      await tester.pump();
      expect(session.isComplete, isFalse, reason: 'before $id is done');
    }
    await tester.tapAt(pointIn('r4'));
    await settle(tester, rounds: 8);
    expect(session.isComplete, isTrue);
    expect(find.byKey(const Key('reward_stub')), findsOneWidget);

    final rows = (await tester.runAsync(
      () => db.select(db.cardProgress).get(),
    ))!;
    expect(rows.single.step, StepType.color.name);
    expect(rows.single.bestStars, 3);
  });

  testWidgets('2–3 year olds see fewer choices (UX audit minor 10)', (
    tester,
  ) async {
    await _open(tester, ageBand: AgeBand.toddler);
    for (final tool in ['fill', 'paint', 'reveal', 'stickers']) {
      expect(find.byKey(Key('tool_$tool')), findsOneWidget, reason: tool);
    }
    for (final tool in ['brush', 'numbers']) {
      expect(find.byKey(Key('tool_$tool')), findsNothing, reason: tool);
    }
    expect(find.byKey(const Key('swatch_7')), findsOneWidget);
    expect(find.byKey(const Key('swatch_8')), findsNothing);
    for (final special in ['swatch_rainbow', 'swatch_glitter', 'pot']) {
      expect(find.byKey(Key(special)), findsNothing, reason: special);
    }
  });

  testWidgets('3–4 keeps every tool, colour and special', (tester) async {
    await _open(tester);
    expect(find.byKey(const Key('tool_numbers')), findsOneWidget);
    expect(find.byKey(const Key('swatch_11')), findsOneWidget);
    expect(find.byKey(const Key('swatch_rainbow')), findsOneWidget);
    expect(find.byKey(const Key('pot')), findsOneWidget);
  });

  testWidgets('brush inside the lines, then done saves the step', (
    tester,
  ) async {
    final (:db, :ctrl, :pointIn, container: _, audio: _) = await _open(tester);
    final session = ctrl.session!;
    final geo = ctrl.geometry!;

    // No done button before anything is painted.
    expect(find.byKey(const Key('done_button')), findsNothing);

    await tester.tap(find.byKey(const Key('tool_brush')));
    await tester.tap(find.byKey(const Key('swatch_2')));
    await tester.pump();

    // A stroke that starts on the letter and runs off it stays the
    // letter's: it is clipped there when painted.
    final start = pointIn('r1');
    final gesture = await tester.startGesture(start);
    for (var i = 1; i <= 10; i++) {
      await gesture.moveTo(start + Offset(i * 30, 0));
      await tester.pump();
    }
    expect(ctrl.liveStroke, isNotNull);
    await gesture.up();
    await tester.pump();
    expect(ctrl.liveStroke, isNull);
    final stroke = session.document.strokes.single;
    expect(stroke.regionId, 'r1');
    expect(stroke.color, kidPalette[2].color);
    expect(stroke.points.length, greaterThan(5));
    expect(session.document.fills, isEmpty);

    // A brush stroke that starts off every region draws nothing.
    final outside =
        tester.getTopLeft(find.byKey(coloringCanvasKey)) + const Offset(2, 2);
    expect(
      geo.hit(
        geo
            .fit(tester.getSize(find.byKey(coloringCanvasKey)))
            .toPage(outside - tester.getTopLeft(find.byKey(coloringCanvasKey))),
      ),
      isNull,
    );
    await tester.dragFrom(outside, const Offset(40, 40));
    await tester.pump();
    expect(session.document.strokes, hasLength(1));

    // Undo takes the stroke back; paint again and finish with done.
    await tester.tap(find.byKey(const Key('undo_button')));
    await tester.pump();
    expect(session.document.strokes, isEmpty);
    expect(find.byKey(const Key('done_button')), findsNothing);
    await tester.dragFrom(pointIn('r2'), const Offset(60, 0));
    await tester.pump();
    expect(session.document.strokes.single.regionId, 'r2');
    expect(session.isComplete, isFalse);

    // Free paint starts anywhere on the page, even off every region.
    await tester.tap(find.byKey(const Key('tool_paint')));
    await tester.pump();
    await tester.dragFrom(outside, const Offset(40, 40));
    await tester.pump();
    expect(session.document.strokes, hasLength(2));
    expect(session.document.strokes.last.regionId, isNull);

    // The done tick stands well away from the clear button (UX audit
    // minor 15).
    final tick = tester.getCenter(find.byKey(const Key('done_button')));
    final trash = tester.getCenter(find.byKey(const Key('clear_button')));
    expect((tick - trash).distance, greaterThan(150));

    await tester.tap(find.byKey(const Key('done_button')));
    await settle(tester, rounds: 8);
    expect(find.byKey(const Key('reward_stub')), findsOneWidget);
    final rows = (await tester.runAsync(
      () => db.select(db.cardProgress).get(),
    ))!;
    expect(rows.single.step, StepType.color.name);
  });

  testWidgets('color by number: wrong colour wiggles and hints, right fills', (
    tester,
  ) async {
    final (:db, :ctrl, :pointIn, :audio, container: _) = await _open(tester);
    final session = ctrl.session!;
    final provider = coloringControllerProvider('page_latin_A', 'latin_A');

    await tester.tap(find.byKey(const Key('tool_numbers')));
    await tester.pump();
    // Page A's own palette: 1 red, 2 green, 3 yellow; the 12 kid colours
    // are hidden.
    expect(find.byKey(const Key('number_swatch_0')), findsOneWidget);
    expect(find.byKey(const Key('number_swatch_1')), findsOneWidget);
    expect(find.byKey(const Key('number_swatch_2')), findsOneWidget);
    expect(find.byKey(const Key('number_swatch_3')), findsNothing);
    expect(find.byKey(const Key('swatch_0')), findsNothing);
    expect(ctrl.targets, {'r1': 0, 'r2': 0, 'r3': 1, 'r4': 2});

    // Green on the letter (number 1, red): nothing fills, the right number
    // glows and its colour is spoken.
    await tester.tap(find.byKey(const Key('number_swatch_1')));
    await tester.pump();
    await tester.tapAt(pointIn('r1'));
    await tester.pump();
    expect(session.document.fills, isEmpty);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(ColoringScreen)),
    );
    expect(container.read(provider).hintNumber, 0);
    expect(container.read(provider).wrongRegion, 'r1');
    expect(audio.spoken.last, 'Red');
    await tester.pump(const Duration(milliseconds: 600)); // wiggle ends

    // The right colours fill and finish the page.
    await tester.tap(find.byKey(const Key('number_swatch_0')));
    await tester.pump();
    expect(container.read(provider).hintNumber, isNull);
    await tester.tapAt(pointIn('r1'));
    await tester.pump();
    expect(ctrl.isNumberDone('r1'), isTrue);
    expect(ctrl.isNumberDone('r2'), isFalse);
    await tester.tapAt(pointIn('r2')); // the apple is red too
    await tester.tap(find.byKey(const Key('number_swatch_1')));
    await tester.tapAt(pointIn('r3'));
    await tester.tap(find.byKey(const Key('number_swatch_2')));
    await tester.tapAt(pointIn('r4'));
    await settle(tester, rounds: 8);
    expect(session.isComplete, isTrue);
    expect(find.byKey(const Key('reward_stub')), findsOneWidget);
    final rows = (await tester.runAsync(
      () => db.select(db.cardProgress).get(),
    ))!;
    expect(rows.single.step, StepType.color.name);
  });

  testWidgets('rainbow and glitter fill; a brush goes back to a plain colour', (
    tester,
  ) async {
    final (:ctrl, :pointIn, :audio, container: _, db: _) = await _open(tester);
    final session = ctrl.session!;
    final container = ProviderScope.containerOf(
      tester.element(find.byType(ColoringScreen)),
    );
    final provider = coloringControllerProvider('page_latin_A', 'latin_A');

    await tester.tap(find.byKey(const Key('swatch_4')));
    await tester.tap(find.byKey(const Key('swatch_rainbow')));
    await tester.pump();
    expect(audio.spoken.last, 'Rainbow');
    await tester.tapAt(pointIn('r1'));
    await tester.pump();
    expect(session.document.fills['r1'], const RainbowFill());

    await tester.tap(find.byKey(const Key('swatch_glitter')));
    await tester.pump();
    expect(audio.spoken.last, 'Glitter');
    await tester.tapAt(pointIn('r1'));
    await tester.pump();
    expect(session.document.fills['r1'], isA<GlitterFill>());

    // Rainbow and glitter are fills only: the brush hides them and rings
    // the last plain colour (blue) again.
    await tester.tap(find.byKey(const Key('tool_brush')));
    await tester.pump();
    expect(find.byKey(const Key('swatch_glitter')), findsNothing);
    expect(container.read(provider).selectedColor, 4);
  });

  testWidgets(
    'pattern swatch: stripes in the last colour, tap again for dots',
    (tester) async {
      final (:ctrl, :pointIn, :audio, :container, db: _) = await _open(tester);
      final session = ctrl.session!;
      final provider = coloringControllerProvider('page_latin_A', 'latin_A');
      final red = kidPalette[0].color;

      await tester.tap(find.byKey(const Key('swatch_0')));
      await tester.tap(find.byKey(const Key('swatch_pattern')));
      await tester.pump();
      expect(audio.spoken.last, 'Stripes');
      await tester.tapAt(pointIn('r1'));
      await tester.pump();
      expect(
        session.document.fills['r1'],
        PatternFill(red, PatternKind.stripes),
      );

      // Tapping the chosen pattern again moves to the next one.
      await tester.tap(find.byKey(const Key('swatch_pattern')));
      await tester.pump();
      expect(audio.spoken.last, 'Dots');
      await tester.tapAt(pointIn('r2'));
      await tester.pump();
      expect(session.document.fills['r2'], PatternFill(red, PatternKind.dots));

      // Patterns are fills only: a brush rings the last plain colour again.
      await tester.tap(find.byKey(const Key('tool_brush')));
      await tester.pump();
      expect(find.byKey(const Key('swatch_pattern')), findsNothing);
      expect(container.read(provider).selectedColor, 0);
    },
  );

  testWidgets('mixing pot: red and yellow make orange, used to fill', (
    tester,
  ) async {
    final (:ctrl, :pointIn, :audio, container: _, db: _) = await _open(tester);
    final session = ctrl.session!;
    final container = ProviderScope.containerOf(
      tester.element(find.byType(ColoringScreen)),
    );
    final provider = coloringControllerProvider('page_latin_A', 'latin_A');
    Color kid(String name) =>
        kidPalette.firstWhere((k) => k.name == name).color;

    await tester.tap(find.byKey(const Key('pot')));
    await tester.pump();
    expect(container.read(provider).mixing, isTrue);
    await tester.tap(find.byKey(const Key('swatch_0'))); // red
    await tester.pump();
    expect(container.read(provider).pot, [kid('Red')]);
    await tester.tap(find.byKey(const Key('swatch_2'))); // yellow
    await tester.pump();
    final s = container.read(provider);
    expect(s.mixing, isFalse);
    expect(s.mixed, kid('Orange'));
    expect(s.selectedColor, ColoringController.mixedIndex);
    expect(audio.spoken.last, 'Orange');

    await tester.tapAt(pointIn('r1'));
    await tester.pump();
    expect(session.document.fills['r1'], SolidFill(kid('Orange')));

    // Another colour, then the pot picks the mix again.
    await tester.tap(find.byKey(const Key('swatch_4')));
    await tester.tap(find.byKey(const Key('pot')));
    await tester.pump();
    expect(
      container.read(provider).selectedColor,
      ColoringController.mixedIndex,
    );
    expect(container.read(provider).mixing, isFalse);
    // The mix paints with the brush too.
    await tester.tap(find.byKey(const Key('tool_brush')));
    await tester.pump();
    expect(
      container.read(provider).selectedColor,
      ColoringController.mixedIndex,
    );
    await tester.dragFrom(pointIn('r2'), const Offset(60, 0));
    await tester.pump();
    expect(session.document.strokes.single.color, kid('Orange'));
  });

  testWidgets('stickers: put down, drag, pinch, drag off to remove', (
    tester,
  ) async {
    final (:ctrl, :audio, container: _, db: _, pointIn: _) = await _open(
      tester,
    );
    final session = ctrl.session!;
    final geo = ctrl.geometry!;
    final canvas = tester.getRect(find.byKey(coloringCanvasKey));
    final fit = geo.fit(canvas.size);
    Offset toPage(Offset global) => fit.toPage(global - canvas.topLeft);

    await tester.tap(find.byKey(const Key('tool_stickers')));
    await tester.pump();
    expect(find.byKey(const Key('swatch_0')), findsNothing);
    expect(find.byKey(const Key('pot')), findsNothing);
    await tester.tap(find.byKey(const Key('sticker_1')));
    await tester.pump();
    expect(audio.spoken.last, 'Heart');

    // A tap puts the chosen sticker down where the finger was.
    final spot = canvas.center + const Offset(-40, -40);
    await tester.tapAt(spot);
    await tester.pump();
    final placed = session.document.stickers.single;
    expect(placed.shape, 'heart');
    expect((placed.center - toPage(spot)).distance, lessThan(1));
    expect(find.byKey(const Key('done_button')), findsOneWidget);

    // One finger on it drags it.
    await tester.dragFrom(spot, const Offset(60, 20));
    await tester.pump();
    final dragged = session.document.stickers.single;
    expect(dragged.center.dx, greaterThan(placed.center.dx + 20));
    expect(session.document.stickers, hasLength(1));

    // Two fingers spread it bigger.
    final at = fit.toCanvas(dragged.center) + canvas.topLeft;
    final a = await tester.startGesture(at - const Offset(10, 0), pointer: 1);
    final b = await tester.startGesture(at + const Offset(30, 0), pointer: 2);
    for (var i = 1; i <= 5; i++) {
      await a.moveTo(at - Offset(10 + i * 6.0, 0));
      await b.moveTo(at + Offset(30 + i * 6.0, 0));
      await tester.pump();
    }
    await a.up();
    await b.up();
    await tester.pump();
    final pinched = session.document.stickers.single;
    expect(pinched.size, greaterThan(dragged.size * 1.3));

    // Dragged off the page, it is taken away; undo brings it back.
    final now = fit.toCanvas(pinched.center) + canvas.topLeft;
    await tester.dragFrom(now, Offset(0, canvas.bottom - now.dy + 40));
    await tester.pump();
    expect(session.document.stickers, isEmpty);
    await tester.tap(find.byKey(const Key('undo_button')));
    await tester.pump();
    expect(session.document.stickers.single, pinched);
  });

  testWidgets(
    'magic reveal: rub the cover off, the picture finishes the page',
    (tester) async {
      final (:db, :ctrl, :container, :audio, pointIn: _) = await _open(tester);
      final session = ctrl.session!;

      await tester.tap(find.byKey(const Key('tool_reveal')));
      await tester.pump();
      // Picking the wand says how to use it (UX audit 2026-12).
      expect(
        audio.spoken.last,
        'Rub the picture with your finger to find what is hiding!',
      );
      final mask = ctrl.reveal!;
      expect(mask.revealed, 0);
      // No colours or pot to pick; undo and clear wait for the reveal.
      expect(find.byKey(const Key('swatch_0')), findsNothing);
      expect(find.byKey(const Key('pot')), findsNothing);
      final undo = tester.widget<GameButton>(
        find.byKey(const Key('undo_button')),
      );
      expect(undo.onPressed, isNull);

      // Rub across the page in rows, top to bottom.
      final canvas = tester.getRect(find.byKey(coloringCanvasKey));
      Future<void> rubRow(double y) async {
        final g = await tester.startGesture(Offset(canvas.left + 2, y));
        for (var x = canvas.left + 2; x < canvas.right; x += 20) {
          await g.moveTo(Offset(x, y));
        }
        await g.up();
        await tester.pump();
      }

      await rubRow(canvas.center.dy);
      expect(mask.revealed, inExclusiveRange(0, RevealMask.doneAt));
      expect(ctrl.reveal, same(mask));
      expect(session.document.isEmpty, isTrue);

      for (var y = canvas.top + 2; y < canvas.bottom; y += 16) {
        if (ctrl.reveal == null) break;
        await rubRow(y);
      }
      // Revealed: the picture is the page, the fill tool is back, and the
      // step saves like a filled page.
      expect(ctrl.reveal, isNull);
      expect(ctrl.revealed, same(mask));
      expect(session.isComplete, isTrue);
      expect(session.document.fills, ctrl.revealPicture.fills);
      expect(
        container
            .read(coloringControllerProvider('page_latin_A', 'latin_A'))
            .tool,
        ColoringTool.fill,
      );
      await settle(tester, rounds: 8);
      expect(find.byKey(const Key('reward_stub')), findsOneWidget);
      final rows = (await tester.runAsync(
        () => db.select(db.cardProgress).get(),
      ))!;
      expect(rows.single.step, StepType.color.name);
    },
  );
}

/// Opens page_latin_A for card latin_A with a fresh child and database.
Future<
  ({
    ProviderContainer container,
    AppDatabase db,
    FakeAudio audio,
    ColoringController ctrl,
    Offset Function(String) pointIn,
  })
>
_open(WidgetTester tester, {AgeBand ageBand = AgeBand.preK}) async {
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
        .create(nickname: 'Kid', avatar: 'fox', ageBand: ageBand),
  ))!;
  await tester.runAsync(
    () => container.read(activeProfileProvider.notifier).select(child),
  );

  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) =>
            const ColoringScreen(pageId: 'page_latin_A', cardId: 'latin_A'),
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
    coloringControllerProvider('page_latin_A', 'latin_A').notifier,
  );
  final geo = ctrl.geometry!;
  final origin = tester.getTopLeft(find.byKey(coloringCanvasKey));
  final fit = geo.fit(tester.getSize(find.byKey(coloringCanvasKey)));

  // A tappable canvas point inside each region.
  Offset pointIn(String id) {
    final r = geo.regions.firstWhere((r) => r.id == id);
    for (var y = r.bounds.top; y <= r.bounds.bottom; y += 6) {
      for (var x = r.bounds.left; x <= r.bounds.right; x += 6) {
        if (geo.hit(Offset(x, y)) == id)
          return origin + fit.toCanvas(Offset(x, y));
      }
    }
    throw StateError('no tappable point in $id');
  }

  return (
    container: container,
    db: db,
    audio: audio,
    ctrl: ctrl,
    pointIn: pointIn,
  );
}
