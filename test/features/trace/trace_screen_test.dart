import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/audio/audio_providers.dart';
import 'package:smart_kids_doodle/core/audio/sfx.dart';
import 'package:smart_kids_doodle/core/content/content_providers.dart';
import 'package:smart_kids_doodle/core/content/content_repository.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/features/trace/trace_controller.dart';
import 'package:smart_kids_doodle/features/trace/trace_screen.dart';

import '../../core/audio/sfx_test.dart' show FakeSfx;
import '../../core/content/content_repository_test.dart' show DiskPackAssets;
import '../../core/tracing/trace_helpers.dart';

void main() {
  late ContentRepository repo;

  Future<ProviderContainer> pump(
    WidgetTester tester,
    String card, {
    SfxPlayer? sfx,
  }) async {
    await tester.runAsync(() async {
      repo = await ContentRepository.load(DiskPackAssets());
    });
    final container = ProviderContainer(
      overrides: [
        contentRepositoryProvider.overrideWith((ref) => repo),
        if (sfx != null) sfxPlayerProvider.overrideWithValue(sfx),
      ],
    );
    addTearDown(container.dispose);
    await container.read(contentRepositoryProvider.future);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: TraceScreen(cardId: card, mode: TraceMode.dotGuide),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return container;
  }

  testWidgets('shows only icons: no text, home button >= 72dp', (tester) async {
    await pump(tester, 'latin_A');
    expect(find.byType(Text), findsNothing);
    expect(
      tester.getSize(find.byKey(const Key('home_button'))).shortestSide,
      greaterThanOrEqualTo(72),
    );
    expect(find.byIcon(Icons.star_border_rounded), findsNWidgets(3));
  });

  testWidgets('tracing every stroke of A earns 3 stars', (tester) async {
    final container = await pump(tester, 'latin_A');
    final ctrl = container.read(
      traceControllerProvider('latin_A', TraceMode.dotGuide).notifier,
    );
    final origin = tester.getTopLeft(find.byKey(traceCanvasKey));

    for (final g in ctrl.session!.strokes) {
      final pts = walk(g);
      final gesture = await tester.startGesture(origin + g.start);
      for (final p in pts) {
        await gesture.moveTo(origin + p);
      }
      await gesture.up();
      await tester.pump();
    }
    expect(ctrl.session!.isComplete, isTrue);
    expect(find.byIcon(Icons.star_rounded), findsNWidgets(3));
  });

  testWidgets('opened before the packs load, the strokes appear once they do', (
    tester,
  ) async {
    late ContentRepository loaded;
    await tester.runAsync(() async {
      loaded = await ContentRepository.load(DiskPackAssets());
    });
    final pending = Completer<ContentRepository>();
    final container = ProviderContainer(
      overrides: [
        contentRepositoryProvider.overrideWith((ref) => pending.future),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: TraceScreen(cardId: 'latin_A', mode: TraceMode.dotGuide),
        ),
      ),
    );
    await tester.pump();
    final ctrl = container.read(
      traceControllerProvider('latin_A', TraceMode.dotGuide).notifier,
    );
    expect(ctrl.session, isNull);

    pending.complete(loaded);
    await tester.pump();
    await tester.pump();
    expect(ctrl.session, isNotNull);
    expect(ctrl.session!.strokes, isNotEmpty);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a second finger is ignored while one is tracing', (
    tester,
  ) async {
    final container = await pump(tester, 'latin_A');
    final ctrl = container.read(
      traceControllerProvider('latin_A', TraceMode.dotGuide).notifier,
    );
    final origin = tester.getTopLeft(find.byKey(traceCanvasKey));
    final g = ctrl.session!.strokes.first;

    final first = await tester.startGesture(origin + g.start, pointer: 1);
    final second = await tester.startGesture(
      const Offset(500, 500),
      pointer: 2,
    );
    await second.moveTo(const Offset(520, 520));
    await first.moveTo(origin + g.pointAt(40));
    expect(ctrl.session!.progressOf(0), greaterThan(0));
    await first.up();
    await second.up();
  });

  testWidgets('wrong stroke and off path play soft cues, not on every move', (
    tester,
  ) async {
    final sfx = FakeSfx();
    final container = await pump(tester, 'latin_A', sfx: sfx);
    final ctrl = container.read(
      traceControllerProvider('latin_A', TraceMode.dotGuide).notifier,
    );
    final origin = tester.getTopLeft(find.byKey(traceCanvasKey));
    final strokes = ctrl.session!.strokes;

    // Touching the crossbar's start before its turn: the nudge.
    final wrong = await tester.startGesture(origin + strokes.last.start);
    await wrong.up();
    await tester.pump();
    expect(sfx.played.map((p) => p.$1), [Sfx.nudge]);

    // Sliding off the path again and again: one drift only.
    final g = strokes.first;
    final gesture = await tester.startGesture(origin + g.start);
    await gesture.moveTo(origin + g.pointAt(20));
    for (var i = 0; i < 5; i++) {
      await gesture.moveTo(origin + g.pointAt(30) + Offset(200, 10.0 * i));
    }
    await gesture.moveTo(origin + g.pointAt(40));
    await gesture.moveTo(origin + g.pointAt(40) + const Offset(200, 0));
    await gesture.up();
    await tester.pump();
    expect(sfx.played.map((p) => p.$1), [Sfx.nudge, Sfx.drift]);
  });

  testWidgets('idle for 5 s shows the hint hand; touching hides it', (
    tester,
  ) async {
    final container = await pump(tester, 'latin_A');
    final ctrl = container.read(
      traceControllerProvider('latin_A', TraceMode.dotGuide).notifier,
    );
    expect(ctrl.hintHand, isNull);
    await tester.pump(const Duration(seconds: 4));
    expect(ctrl.hintHand, isNull);
    await tester.pump(const Duration(seconds: 2));
    expect(ctrl.hintHand, isNotNull);
    expect(
      container
          .read(traceControllerProvider('latin_A', TraceMode.dotGuide))
          .hintActive,
      isTrue,
    );

    final origin = tester.getTopLeft(find.byKey(traceCanvasKey));
    final g = ctrl.session!.strokes.first;
    final gesture = await tester.startGesture(origin + g.start);
    await tester.pump();
    expect(ctrl.hintHand, isNull);
    await gesture.up();
    await tester.pump(const Duration(seconds: 6)); // back again after a pause
    expect(ctrl.hintHand, isNotNull);
    // Leave no timers behind.
    await tester.pumpWidget(const SizedBox());
    container.dispose();
  });
}
