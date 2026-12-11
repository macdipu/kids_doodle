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
        .create(nickname: 'Kid', avatar: 'fox', ageBand: AgeBand.preK),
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
    await tester.tap(find.byKey(const Key('color_4')));
    await tester.tap(find.byKey(const Key('brush_neon')));
    await tester.tap(find.byKey(const Key('size_2')));
    await tester.tap(find.byKey(const Key('bg_night')));
    await tester.tap(find.byKey(const Key('mirror_button')));
    await tester.pump();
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
    await tester.tap(find.byKey(const Key('brush_stamp')));
    await tester.pump();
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
    // Every touch target on the pad.
    final toolKeys = [
      for (final b in drawingBrushes) 'brush_${b.name}',
      for (var i = 0; i < kidPalette.length; i++) 'color_$i',
      for (var i = 0; i < drawingSizes.length; i++) 'size_$i',
      for (final id in drawingBackgrounds) 'bg_$id',
      'undo_button',
      'redo_button',
      'mirror_button',
      'replay_button',
      'clear_button',
      'home_button',
    ];

    void expectTargets(WidgetTester tester, List<String> keys) {
      for (final k in keys) {
        final size = tester.getSize(find.byKey(Key(k)));
        expect(size.width, greaterThanOrEqualTo(64), reason: k);
        expect(size.height, greaterThanOrEqualTo(64), reason: k);
      }
    }

    // `old` is the side of the square canvas this screen had before
    // ADR-066, worked out from that layout (top bar 88, tool rows 238,
    // 12 px side padding, 12 px rim).
    for (final (name, size, minWidth, minHeight, old) in [
      ('phone portrait', const Size(412, 915), 380.0, 520.0, 376.0),
      ('phone landscape', const Size(915, 412), 480.0, 360.0, 74.0),
      ('tablet landscape', const Size(1280, 800), 800.0, 740.0, 462.0),
    ]) {
      testWidgets(name, (tester) async {
        final h = await openPad(tester, size: size);
        expect(tester.takeException(), isNull); // no overflow
        final canvas = tester.getRect(find.byKey(drawingCanvasKey));
        expect(canvas.width, greaterThanOrEqualTo(minWidth));
        expect(canvas.height, greaterThanOrEqualTo(minHeight));
        expect(canvas.width * canvas.height, greaterThan(old * old * 1.5));
        expect((Offset.zero & size).contains(canvas.bottomRight), isTrue);
        expectTargets(tester, toolKeys);

        // The drawing takes the canvas's shape and draws where touched.
        final controller = h.container.read(
          drawingControllerProvider(newDrawing).notifier,
        );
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

        // The stamp shapes appear without resizing the canvas.
        // The brush row may scroll sideways on a phone.
        await tester.ensureVisible(find.byKey(const Key('brush_stamp')));
        await tester.pump();
        await tester.tap(find.byKey(const Key('brush_stamp')));
        await tester.pump();
        expect(controller.session.brush, BrushType.stamp);
        expect(tester.takeException(), isNull);
        expect(tester.getRect(find.byKey(drawingCanvasKey)), canvas);
        expectTargets(tester, [for (final s in stampShapes) 'shape_$s']);
      });
    }

    testWidgets('landscape: tool panel left, actions right', (tester) async {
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
    });

    testWidgets('landscape, left-handed: tool panel on the right', (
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
      // Centred in the space between the top bar and the tool rows.
      expect(canvas.center.dx, closeTo(206, 0.5));
      // Drawing on it keeps the square shape.
      await stroke(tester, canvas.center, canvas.center + const Offset(40, 0));
      expect(controller.session.document.aspect, 1);
    });
  });
}
