import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/app/app.dart';
import 'package:smart_kids_doodle/app/router.dart';
import 'package:smart_kids_doodle/core/artwork/artwork_repository.dart';
import 'package:smart_kids_doodle/core/audio/audio_providers.dart';
import 'package:smart_kids_doodle/core/coloring/palette.dart';
import 'package:smart_kids_doodle/core/content/content_providers.dart';
import 'package:smart_kids_doodle/core/content/content_repository.dart';
import 'package:smart_kids_doodle/core/db/app_database.dart';
import 'package:smart_kids_doodle/core/db/artwork_dao.dart';
import 'package:smart_kids_doodle/core/db/db_providers.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/domain/profile_models.dart';
import 'package:smart_kids_doodle/core/drawing/draw_stroke.dart';
import 'package:smart_kids_doodle/core/progress/progress_providers.dart';
import 'package:smart_kids_doodle/core/shapes/shape_paths.dart';
import 'package:smart_kids_doodle/core/widgets/game_button.dart';
import 'package:smart_kids_doodle/features/drawing/drawing_controller.dart';
import 'package:smart_kids_doodle/features/drawing/drawing_screen.dart';
import 'package:smart_kids_doodle/features/drawing/drawing_tool_set.dart';

import '../../core/content/content_repository_test.dart' show DiskPackAssets;
import '../child_flow/child_flow_test.dart' show FakeAudio, settle;

Future<void> stroke(WidgetTester tester, Offset from, Offset to) async {
  final g = await tester.startGesture(from);
  await g.moveTo(Offset.lerp(from, to, 0.5)!);
  await g.moveTo(to);
  await g.up();
  await tester.pump();
}

class Harness {
  Harness(this.container, this.db, this.audio, this.child);

  final ProviderContainer container;
  final AppDatabase db;
  final FakeAudio audio;
  final ChildProfile child;
}

Future<Harness> openPad(
  WidgetTester tester, {
  String path = '/draw/new',
  Size size = const Size(800, 1400),
  bool leftHanded = false,
  AgeBand ageBand = AgeBand.preK,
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
  var child = (await tester.runAsync(
    () => container
        .read(profileRepositoryProvider)
        .create(nickname: 'Kid', avatar: 'fox', ageBand: ageBand),
  ))!;
  if (leftHanded) {
    child = child.copyWith(settings: child.settings.copyWith(leftHanded: true));
  }
  await tester.runAsync(
    () => container.read(activeProfileProvider.notifier).select(child),
  );

  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const App()),
  );
  container.read(routerProvider).go(path);
  await settle(tester);
  return Harness(container, db, audio, child);
}

void main() {
  testWidgets('draw, change tools, undo/redo, save and reopen', (tester) async {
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
    await tester.runAsync(
      () => container.read(activeProfileProvider.notifier).select(child),
    );

    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const App()),
    );
    container.read(routerProvider).go('/draw/new');
    await settle(tester);
    expect(find.byKey(drawingCanvasKey), findsOneWidget);

    final provider = drawingControllerProvider(newDrawing);
    final controller = container.read(provider.notifier);
    final box = tester.getRect(find.byKey(drawingCanvasKey));
    final a = box.topLeft + Offset(box.width * 0.2, box.height * 0.3);
    final b = box.topLeft + Offset(box.width * 0.6, box.height * 0.5);

    // Nothing to undo/replay yet.
    bool enabled(String key) =>
        tester
            .widget<GameButton>(
              find.descendant(
                of: find.byKey(Key(key)),
                matching: find.byType(GameButton),
              ),
            )
            .onPressed !=
        null;
    expect(enabled('undo_button'), isFalse);
    expect(enabled('replay_button'), isFalse);

    await stroke(tester, a, b);
    expect(controller.session.strokes, hasLength(1));
    expect(enabled('undo_button'), isTrue);
    expect(enabled('replay_button'), isTrue);
    // The new drawing took the canvas's shape, and points are stored as
    // fractions of the canvas width (ADR-066).
    final aspect = controller.session.aspect;
    expect(aspect, closeTo(box.width / box.height, 0.01));
    final p = controller.session.strokes.single.points.first;
    expect(p.dx, closeTo(0.2, 0.02));
    expect(p.dy, closeTo(0.3 / aspect, 0.02));

    // Tools: colour (name spoken), brush, size, background, mirror.
    // Each sits in the tray its dock button opens (ADR-071).
    Future<void> pick(String dock, String key) async {
      await tester.tap(find.byKey(Key(dock)));
      await tester.pump();
      await tester.tap(find.byKey(Key(key)));
      await tester.pump();
    }

    await pick('dock_color', 'color_4');
    await pick('dock_brush', 'brush_neon');
    await pick('dock_size', 'size_2');
    await pick('dock_more', 'bg_night');
    await pick('dock_more', 'mirror_button');
    expect(audio.spoken, contains('Blue'));
    // A new pad said what it is for on entry (UX audit 2026-12).
    expect(audio.spoken.first, 'Draw anything you like with your finger!');
    await stroke(tester, a, b + const Offset(0, 40));
    final s2 = controller.session.strokes.last;
    expect(s2.brush.name, 'neon');
    expect(s2.mirror, isTrue);
    expect(controller.session.background, 'night');
    expect(controller.session.strokes, hasLength(2));

    // Undo/redo.
    await tester.tap(find.byKey(const Key('undo_button')));
    await tester.pump();
    expect(controller.session.strokes, hasLength(1));
    await tester.tap(find.byKey(const Key('redo_button')));
    await tester.pump();
    expect(controller.session.strokes, hasLength(2));

    // Stamp brush: the shape name is spoken on drop (FR-DRW-03).
    await pick('dock_brush', 'brush_stamp');
    await tester.tap(find.byKey(const Key('shape_heart')));
    await tester.pump();
    await stroke(tester, a, a + const Offset(60, 0));
    expect(audio.spoken, contains('heart'));
    expect(controller.session.strokes.last.shape, 'heart');

    // A second finger is ignored while one is drawing.
    final g1 = await tester.startGesture(a);
    final g2 = await tester.startGesture(b);
    await g2.moveTo(b + const Offset(30, 30));
    await g2.up();
    await g1.up();
    await tester.pump();
    expect(controller.session.strokes, hasLength(4));

    // The screen hands the save its baked strokes, so the thumbnail is
    // scaled from them instead of redrawing every stroke (ADR-064, NFR-05).
    final baked = controller.bakedImage!(controller.session.document);
    expect(baked, isNotNull);
    expect((baked!.width, baked.height), (box.width.ceil(), box.height.ceil()));
    baked.dispose();

    // Save, then reopen by id: strokes and background come back.
    await tester.runAsync(controller.saveNow);
    final saved = await tester.runAsync(() => db.select(db.artworks).get());
    expect(saved, hasLength(1));
    expect(saved!.single.kind, ArtworkRepository.drawingKind);
    final id = saved.single.id;

    container.read(routerProvider).go('/home');
    await settle(tester);
    container.read(routerProvider).go('/draw/$id');
    await settle(tester);
    final reopened = container.read(drawingControllerProvider(id).notifier);
    expect(reopened.session.strokes, hasLength(4));
    expect(reopened.session.aspect, closeTo(aspect, 0.0001));
    expect(reopened.session.background, 'night');
    expect(reopened.session.strokes[1].mirror, isTrue);
  });

  testWidgets('replay locks the tools and can be stopped; clear asks first', (
    tester,
  ) async {
    final h = await openPad(tester);
    final controller = h.container.read(
      drawingControllerProvider(newDrawing).notifier,
    );
    final box = tester.getRect(find.byKey(drawingCanvasKey));
    final a = box.topLeft + Offset(box.width * 0.2, box.height * 0.3);
    await stroke(tester, a, a + const Offset(120, 60));
    await stroke(tester, a + const Offset(0, 80), a + const Offset(120, 140));

    await tester.tap(find.byKey(const Key('replay_button')));
    await tester.pump();
    expect(
      h.container.read(drawingControllerProvider(newDrawing)).replaying,
      isTrue,
    );
    // Drawing is ignored while it replays.
    await stroke(tester, a, a + const Offset(50, 50));
    expect(controller.session.strokes, hasLength(2));
    await tester.tap(find.byKey(const Key('replay_button'))); // now "stop"
    await tester.pump();
    expect(
      h.container.read(drawingControllerProvider(newDrawing)).replaying,
      isFalse,
    );

    // Clear needs the picture confirmation; "no" keeps the drawing.
    await tester.tap(find.byKey(const Key('clear_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm_no')));
    await tester.pumpAndSettle();
    expect(controller.session.strokes, hasLength(2));
    await tester.tap(find.byKey(const Key('clear_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm_yes')));
    await tester.pumpAndSettle();
    expect(controller.session.strokes, isEmpty);
  });

  group('the canvas fills the screen in any orientation (ADR-066)', () {
    const actionKeys = [
      'home_button',
      'undo_button',
      'redo_button',
      'replay_button',
      'clear_button',
    ];
    const dockKeys = ['dock_color', 'dock_brush', 'dock_size', 'dock_more'];

    // Each dock button and the choices its tray must show for [band].
    List<(String, List<String>)> trays(AgeBand band) {
      final set = DrawingToolSet.forBand(band);
      return [
        ('dock_color', [for (final i in set.colors) 'color_$i']),
        ('dock_brush', [for (final b in set.brushes) 'brush_${b.name}']),
        (
          'dock_size',
          [for (var i = 0; i < drawingSizes.length; i++) 'size_$i'],
        ),
        (
          'dock_more',
          ['mirror_button', for (final id in drawingBackgrounds) 'bg_$id'],
        ),
      ];
    }

    // Every key is a target of at least [min] dp, inside [bounds], and
    // takes a touch at its centre (nothing covers it).
    void expectTargets(
      WidgetTester tester,
      Rect bounds,
      List<String> keys,
      double min,
    ) {
      for (final k in keys) {
        final finder = find.byKey(Key(k));
        final rect = tester.getRect(finder);
        expect(rect.width, greaterThanOrEqualTo(min), reason: k);
        expect(rect.height, greaterThanOrEqualTo(min), reason: k);
        expect(_inside(bounds, rect), isTrue, reason: '$k $rect');
        expect(finder.hitTestable(), findsOneWidget, reason: k);
      }
    }

    // The canvas each size had before ADR-071 (three scrolling tool rows in
    // portrait, a 2-4 column tool panel in landscape), measured with the same
    // harness. The two-level dock must not cost more than 2 % of it.
    for (final (name, size, oldArea) in [
      ('small phone portrait', const Size(360, 640), 336.0 * 306),
      ('phone portrait', const Size(412, 915), 388.0 * 581),
      ('phone landscape', const Size(915, 412), 569.0 * 378),
      ('tablet landscape', const Size(1280, 800), 934.0 * 766),
      ('small phone landscape', const Size(640, 360), 366.0 * 326),
    ]) {
      testWidgets(name, (tester) async {
        final h = await openPad(tester, size: size);
        expect(tester.takeException(), isNull); // no overflow
        final screen = Offset.zero & size;
        final canvas = tester.getRect(find.byKey(drawingCanvasKey));
        expect(canvas.width * canvas.height, greaterThan(oldArea * 0.98));
        expect(screen.contains(canvas.bottomRight), isTrue);
        // Nothing on the pad scrolls.
        expect(
          find.descendant(
            of: find.byType(DrawingScreen),
            matching: find.byType(Scrollable),
          ),
          findsNothing,
        );
        expectTargets(tester, screen, actionKeys, 64);
        expectTargets(tester, screen, dockKeys, 72);

        // Every tray opens over the canvas, shows all its choices on the
        // screen at 72 dp, leaves the canvas as it was, and closes again.
        for (final (dock, keys) in trays(AgeBand.preK)) {
          await tester.tap(find.byKey(Key(dock)));
          await tester.pump();
          expect(tester.takeException(), isNull, reason: dock);
          final tray = tester.getRect(find.byKey(drawingTrayKey));
          expect(_inside(screen, tray), isTrue, reason: '$dock $tray');
          expectTargets(tester, tray, keys, 72);
          expect(tester.getRect(find.byKey(drawingCanvasKey)), canvas);
          await tester.tap(find.byKey(Key(dock)));
          await tester.pump();
          expect(find.byKey(drawingTrayKey), findsNothing, reason: dock);
        }
        // The stamp brush turns the brush tray into the shapes.
        await tester.tap(find.byKey(const Key('dock_brush')));
        await tester.pump();
        await tester.tap(find.byKey(const Key('brush_stamp')));
        await tester.pump();
        expect(tester.takeException(), isNull);
        final shapes = tester.getRect(find.byKey(drawingTrayKey));
        expect(_inside(screen, shapes), isTrue);
        expectTargets(tester, shapes, [
          for (final s in stampShapes) 'shape_$s',
        ], 72);
        expect(find.byKey(const Key('brush_crayon')), findsNothing);
        await tester.tap(find.byKey(const Key('shape_heart')));
        await tester.pump();
        expect(find.byKey(drawingTrayKey), findsNothing);
        expect(tester.getRect(find.byKey(drawingCanvasKey)), canvas);

        // The drawing takes the canvas's shape and draws where touched.
        final controller = h.container.read(
          drawingControllerProvider(newDrawing).notifier,
        );
        expect(controller.session.brush, BrushType.stamp);
        expect(controller.session.shape, 'heart');
        await tester.tap(find.byKey(const Key('dock_brush')));
        await tester.pump();
        await tester.tap(find.byKey(const Key('brush_crayon')));
        await tester.pump();
        expect(
          controller.session.aspect,
          closeTo(canvas.width / canvas.height, 0.01),
        );
        await stroke(
          tester,
          canvas.topLeft + Offset(canvas.width * 0.1, canvas.height * 0.9),
          canvas.topLeft + Offset(canvas.width * 0.9, canvas.height * 0.1),
        );
        final pts = controller.session.strokes.single.points;
        expect(pts.first.dx, closeTo(0.1, 0.01));
        expect(pts.first.dy * canvas.width, closeTo(canvas.height * 0.9, 2));
      });
    }

    testWidgets('2-3 year olds get 6 colours and 4 brushes (ADR-071)', (
      tester,
    ) async {
      const size = Size(360, 640);
      await openPad(tester, size: size, ageBand: AgeBand.toddler);
      final screen = Offset.zero & size;
      for (final (dock, keys) in trays(AgeBand.toddler)) {
        await tester.tap(find.byKey(Key(dock)));
        await tester.pump();
        final tray = tester.getRect(find.byKey(drawingTrayKey));
        expect(_inside(screen, tray), isTrue, reason: dock);
        expectTargets(tester, tray, keys, 72);
        await tester.tap(find.byKey(Key(dock)));
        await tester.pump();
      }
      await tester.tap(find.byKey(const Key('dock_color')));
      await tester.pump();
      expect(find.byKey(const Key('color_6')), findsNothing);
      await tester.tap(find.byKey(const Key('dock_brush')));
      await tester.pump();
      expect(find.byKey(const Key('brush_marker')), findsNothing);
      expect(find.byKey(const Key('brush_stamp')), findsOneWidget);
    });

    testWidgets('a pick sets the tool, says it and closes the tray', (
      tester,
    ) async {
      final h = await openPad(tester, size: const Size(412, 915));
      final controller = h.container.read(
        drawingControllerProvider(newDrawing).notifier,
      );
      Future<void> pick(String dock, String key) async {
        await tester.tap(find.byKey(Key(dock)));
        await tester.pump();
        await tester.tap(find.byKey(Key(key)));
        await tester.pump();
        expect(find.byKey(drawingTrayKey), findsNothing, reason: key);
      }

      // Right-handed, the dock runs left to right, colour first.
      double x(String k) => tester.getCenter(find.byKey(Key(k))).dx;
      expect(x('dock_color'), lessThan(x('dock_more')));

      await pick('dock_color', 'color_4');
      await pick('dock_brush', 'brush_marker');
      await pick('dock_size', 'size_2');
      await pick('dock_more', 'bg_night');
      await pick('dock_more', 'mirror_button');
      final s = controller.session;
      expect(s.color, kidPalette[4].color.toARGB32());
      expect(s.brush, BrushType.marker);
      expect(s.width, drawingSizes[2]);
      expect(s.background, 'night');
      expect(s.mirror, isTrue);
      expect(
        h.audio.spoken,
        containsAll(['Blue', 'Marker', 'Big', 'Night', 'Mirror on!']),
      );

      // The shade closes a tray without drawing.
      await tester.tap(find.byKey(const Key('dock_color')));
      await tester.pump();
      final canvas = tester.getRect(find.byKey(drawingCanvasKey));
      await tester.tapAt(canvas.topCenter + const Offset(0, 40));
      await tester.pump();
      expect(find.byKey(drawingTrayKey), findsNothing);
      expect(s.strokes, isEmpty);

      // A replay closes the tray and locks the dock.
      await stroke(tester, canvas.center, canvas.center + const Offset(60, 0));
      await tester.tap(find.byKey(const Key('dock_size')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('replay_button')));
      await tester.pump();
      expect(find.byKey(drawingTrayKey), findsNothing);
      await tester.tap(find.byKey(const Key('dock_size')), warnIfMissed: false);
      await tester.pump();
      expect(find.byKey(drawingTrayKey), findsNothing);
      await tester.tap(find.byKey(const Key('replay_button')));
      await tester.pump();
    });

    for (final size in const [Size(915, 340), Size(640, 360)]) {
      testWidgets('a short landscape phone keeps one column a side $size', (
        tester,
      ) async {
        // A phone landscape less its status and navigation bars. "More"
        // stands with the actions, so neither column wraps.
        await openPad(tester, size: size);
        expect(tester.takeException(), isNull);
        double x(String k) => tester.getCenter(find.byKey(Key(k))).dx;
        expect(x('dock_size'), closeTo(x('home_button'), 0.5));
        expect(x('dock_color'), closeTo(x('home_button'), 0.5));
        expect(x('dock_more'), closeTo(x('undo_button'), 0.5));
        expect(x('clear_button'), closeTo(x('undo_button'), 0.5));
      });
    }

    testWidgets('landscape: dock left, actions right', (tester) async {
      await openPad(tester, size: const Size(915, 412));
      final canvas = tester.getRect(find.byKey(drawingCanvasKey));
      expect(
        tester.getRect(find.byKey(drawingToolPanelKey)).right,
        lessThanOrEqualTo(canvas.left),
      );
      expect(
        tester.getCenter(find.byKey(const Key('undo_button'))).dx,
        greaterThan(canvas.right),
      );
      await tester.tap(find.byKey(const Key('dock_color')));
      await tester.pump();
      expect(
        tester.getCenter(find.byKey(drawingTrayKey)).dx,
        lessThan(canvas.center.dx),
      );
      // "More" stands with the actions, and its tray opens on that side.
      await tester.tap(find.byKey(const Key('dock_more')));
      await tester.pump();
      expect(
        tester.getCenter(find.byKey(const Key('dock_more'))).dx,
        greaterThan(canvas.right),
      );
      expect(
        tester.getCenter(find.byKey(drawingTrayKey)).dx,
        greaterThan(canvas.center.dx),
      );
    });

    testWidgets('landscape, left-handed: dock and trays on the right', (
      tester,
    ) async {
      await openPad(tester, size: const Size(915, 412), leftHanded: true);
      expect(tester.takeException(), isNull);
      final canvas = tester.getRect(find.byKey(drawingCanvasKey));
      expect(
        tester.getRect(find.byKey(drawingToolPanelKey)).left,
        greaterThanOrEqualTo(canvas.right),
      );
      // Home stays top-left.
      final home = tester.getRect(find.byKey(const Key('home_button')));
      expect(home.right, lessThanOrEqualTo(canvas.left));
      expect(home.top, lessThan(80));
      await tester.tap(find.byKey(const Key('dock_color')));
      await tester.pump();
      expect(
        tester.getCenter(find.byKey(drawingTrayKey)).dx,
        greaterThan(canvas.center.dx),
      );
    });

    testWidgets('portrait, left-handed: the dock runs right to left', (
      tester,
    ) async {
      double x(String k) => tester.getCenter(find.byKey(Key(k))).dx;
      await openPad(tester, size: const Size(360, 640), leftHanded: true);
      expect(tester.takeException(), isNull);
      expect(x('dock_color'), greaterThan(x('dock_more')));
    });

    testWidgets('an old square drawing opens square and centred', (
      tester,
    ) async {
      final h = await openPad(tester, size: const Size(412, 915));
      // Saved before ADR-066: version 1, no aspect.
      const id = 'd_old';
      await tester.runAsync(
        () => ArtworkDao(h.db).upsert(
          id: id,
          profileId: h.child.id,
          kind: ArtworkRepository.drawingKind,
          dataJson: jsonEncode({
            'version': 1,
            'background': 'sky',
            'strokes': [
              {
                'brush': 'crayon',
                'color': 0xFFE53935,
                'width': 0.025,
                'seed': 1,
                'p': [0.1, 0.9, 0.9, 0.1],
                't': [0, 100],
              },
            ],
          }),
          thumbPng: Uint8List(0),
          at: 0,
        ),
      );
      h.container.read(routerProvider).go('/draw/$id');
      await settle(tester);
      final controller = h.container.read(
        drawingControllerProvider(id).notifier,
      );
      expect(controller.session.strokes, hasLength(1));
      expect(controller.session.aspect, 1);
      final canvas = tester.getRect(find.byKey(drawingCanvasKey));
      expect(canvas.width, closeTo(canvas.height, 0.5));
      // Centred in the space between the top bar and the dock.
      expect(canvas.center.dx, closeTo(206, 0.5));
      // Drawing on it keeps the square shape.
      await stroke(tester, canvas.center, canvas.center + const Offset(40, 0));
      expect(controller.session.document.aspect, 1);
    });
  });
}

bool _inside(Rect outer, Rect inner) =>
    inner.left >= outer.left - 0.01 &&
    inner.top >= outer.top - 0.01 &&
    inner.right <= outer.right + 0.01 &&
    inner.bottom <= outer.bottom + 0.01;
