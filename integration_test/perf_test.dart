// Frame timing and input-to-ink latency for tracing, free drawing (every
// brush, 300 strokes in all) and coloring (tap-fill and brush), driven with
// fast simulated finger moves (NFR-01, docs/TESTING.md "Performance").
//
// Run in profile mode so the numbers mean something:
//
//   flutter drive --profile --no-dds --driver=test_driver/perf_driver.dart \
//     --target=integration_test/perf_test.dart -d <device>
//
// (`--no-dds` lets the test reach the VM service for the timeline.) Debug
// numbers mean nothing, so under `flutter test integration_test` (debug)
// this test is skipped.
//
// The driver writes the summaries to build/perf/.

import 'dart:developer' show Timeline;
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart' show kProfileMode;
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/app/app.dart';
import 'package:smart_kids_doodle/app/router.dart';
import 'package:smart_kids_doodle/core/content/content_providers.dart';
import 'package:smart_kids_doodle/core/db/db_providers.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/drawing/draw_stroke.dart';
import 'package:smart_kids_doodle/core/progress/progress_providers.dart';
import 'package:smart_kids_doodle/features/coloring/coloring_controller.dart';
import 'package:smart_kids_doodle/features/coloring/coloring_screen.dart';
import 'package:smart_kids_doodle/features/drawing/drawing_controller.dart';
import 'package:smart_kids_doodle/features/drawing/drawing_screen.dart';
import 'package:smart_kids_doodle/features/trace/trace_controller.dart';
import 'package:smart_kids_doodle/features/trace/trace_screen.dart';

import 'support/stroke_walk.dart';
import 'support/test_database.dart';
import 'support/wait.dart';

/// Time between simulated finger samples: a fast 120 Hz touch screen.
const moveGap = Duration(milliseconds: 8);

/// Strokes drawn across all brushes in the drawing run (TESTING.md).
const drawingStrokes = 300;

/// Pairs each simulated pointer event with the first frame that started
/// after it and reports event -> raster finished. Both clocks are the
/// monotonic clock the engine and `Timeline.now` share on Android, so this
/// is the app's share of input-to-ink; touch-panel and display latency come
/// on top on a real device.
class InkLatencyProbe {
  final _events = <int>[];
  final _frames = <FrameTiming>[];

  void start() => SchedulerBinding.instance.addTimingsCallback(_frames.addAll);

  void mark() => _events.add(Timeline.now);

  Future<Map<String, Object?>> stop() async {
    // FrameTimings arrive in batches up to a second late.
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    SchedulerBinding.instance.removeTimingsCallback(_frames.addAll);
    final frames = [..._frames]
      ..sort(
        (a, b) => a
            .timestampInMicroseconds(FramePhase.buildStart)
            .compareTo(b.timestampInMicroseconds(FramePhase.buildStart)),
      );
    final latencies = <double>[];
    var f = 0;
    for (final e in _events) {
      while (f < frames.length &&
          frames[f].timestampInMicroseconds(FramePhase.buildStart) < e) {
        f++;
      }
      if (f == frames.length) break;
      latencies.add(
        (frames[f].timestampInMicroseconds(FramePhase.rasterFinish) - e) / 1000,
      );
    }
    latencies.sort();
    double pct(double p) => latencies.isEmpty
        ? double.nan
        : latencies[math.min(
            latencies.length - 1,
            (p * latencies.length).floor(),
          )];
    return {
      'events': _events.length,
      'matched': latencies.length,
      'frames': frames.length,
      'mean_ms': latencies.isEmpty
          ? null
          : latencies.reduce((a, b) => a + b) / latencies.length,
      'p50_ms': pct(0.5),
      'p90_ms': pct(0.9),
      'p99_ms': pct(0.99),
      'max_ms': latencies.isEmpty ? null : latencies.last,
    };
  }
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // Let the engine produce frames as a running app does.
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('tracing, drawing and coloring under fast input', (tester) async {
    final db = openTestDatabase();
    addTearDown(db.close);
    final container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
    );
    addTearDown(container.dispose);
    final child = (await tester.runAsync(
      () => container
          .read(profileRepositoryProvider)
          .create(nickname: 'Perf', avatar: 'fox', ageBand: AgeBand.kinder),
    ))!;
    await tester.runAsync(
      () => container.read(activeProfileProvider.notifier).select(child),
    );
    // As on the child's path, the packs are loaded (by the home map) before
    // an activity opens.
    await tester.runAsync(
      () => container.read(contentRepositoryProvider.future),
    );
    final router = container.read(routerProvider);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const App()),
    );
    await pumpFor(tester, const Duration(seconds: 2));

    final report = binding.reportData ??= <String, dynamic>{};

    /// One finger stroke through [points], a sample every [moveGap].
    Future<void> stroke(List<Offset> points, InkLatencyProbe probe) async {
      final g = await tester.startGesture(points.first);
      probe.mark();
      for (final p in points.skip(1)) {
        await Future<void>.delayed(moveGap);
        await g.moveTo(p);
        probe.mark();
      }
      await g.up();
    }

    Future<void> measure(
      String name,
      Future<void> Function(InkLatencyProbe probe) action,
    ) async {
      final probe = InkLatencyProbe();
      debugPrint('PERF_PHASE $name start');
      await binding.watchPerformance(() async {
        probe.start();
        await action(probe);
      }, reportKey: '${name}_frames');
      report['${name}_latency'] = await probe.stop();
      debugPrint('PERF_PHASE $name end ${report['${name}_latency']}');
    }

    // --- Tracing: free trace of A to E with dense samples. ---
    await binding.traceAction(() async {
      await measure('tracing', (probe) async {
        for (final letter in ['A', 'B', 'C', 'D', 'E']) {
          final card = 'latin_$letter';
          debugPrint('PERF_NAV /card/$card/trace?mode=free');
          router.go('/card/$card/trace?mode=free');
          await pumpUntilFound(tester, find.byKey(traceCanvasKey));
          final ctrl = container.read(
            traceControllerProvider(card, TraceMode.free).notifier,
          );
          // The stroke set loads with the content packs.
          await pumpUntil(
            tester,
            () => ctrl.session != null,
            reason: '$card strokes',
          );
          await pumpFor(tester, const Duration(milliseconds: 600));
          final origin = tester.getTopLeft(find.byKey(traceCanvasKey));
          for (final g in ctrl.session!.strokes) {
            await stroke([
              for (final p in walk(g, spacing: 4)) origin + p,
            ], probe);
          }
          await pumpFor(tester, const Duration(milliseconds: 600));
        }
      });
    }, reportKey: 'tracing_timeline');

    // --- Drawing: 300 zigzag strokes spread over every brush. ---
    debugPrint('PERF_NAV /draw/$newDrawing');
    router.go('/draw/$newDrawing');
    await pumpUntilFound(tester, find.byKey(drawingCanvasKey));
    await pumpFor(tester, const Duration(seconds: 1));
    final box = tester.getRect(find.byKey(drawingCanvasKey));
    final rnd = math.Random(7);
    List<Offset> zigzag() {
      final y0 = box.top + box.height * (0.15 + 0.7 * rnd.nextDouble());
      return [
        for (var i = 0; i <= 30; i++)
          Offset(
            box.left + box.width * (0.1 + 0.8 * i / 30),
            y0 + (i.isEven ? -1 : 1) * box.height * 0.06,
          ),
      ];
    }

    final perBrush = (drawingStrokes / drawingBrushes.length).ceil();
    final drawing = container.read(
      drawingControllerProvider(newDrawing).notifier,
    );
    for (final brush in drawingBrushes) {
      // Brushes sit in the tray the dock's brush button opens (ADR-071);
      // the stamp brush then offers its shapes, and a shape closes it.
      await tester.tap(find.byKey(const Key('dock_brush')));
      await tester.pump();
      await tester.tap(find.byKey(Key('brush_${brush.name}')));
      await tester.pump();
      if (brush == BrushType.stamp) {
        await tester.tap(find.byKey(const Key('shape_star')));
      }
      await pumpFor(tester, const Duration(milliseconds: 300));
      await measure('drawing_${brush.name}', (probe) async {
        for (var i = 0; i < perBrush; i++) {
          await stroke(zigzag(), probe);
        }
      });
    }
    report['drawing_strokes'] = drawing.session.strokes.length;

    // --- Coloring: fast tap-fill on a many-region page, then the brush. ---
    const page = 'page_fruits_grapes';
    debugPrint('PERF_NAV /coloring/$page');
    router.go('/coloring/$page');
    await pumpUntilFound(tester, find.byKey(coloringCanvasKey));
    await pumpFor(tester, const Duration(seconds: 1));
    final coloring = container.read(
      coloringControllerProvider(page, null).notifier,
    );
    final geo = coloring.geometry!;
    final origin = tester.getTopLeft(find.byKey(coloringCanvasKey));
    final fit = geo.fit(tester.getSize(find.byKey(coloringCanvasKey)));
    Offset? pointIn(String id) {
      final r = geo.regions.firstWhere((r) => r.id == id);
      for (var y = r.bounds.top; y <= r.bounds.bottom; y += 4) {
        for (var x = r.bounds.left; x <= r.bounds.right; x += 4) {
          if (geo.hit(Offset(x, y)) == id) {
            return origin + fit.toCanvas(Offset(x, y));
          }
        }
      }
      return null;
    }

    final points = [for (final r in geo.regions) ?pointIn(r.id)];
    report['coloring_regions'] = points.length;
    await measure('coloring_fill', (probe) async {
      for (var i = 0; i < 120; i++) {
        if (i % 6 == 0) {
          await tester.tap(find.byKey(Key('swatch_${(i ~/ 6) % 12}')));
        }
        final g = await tester.startGesture(points[i % points.length]);
        probe.mark();
        await Future<void>.delayed(const Duration(milliseconds: 40));
        await g.up();
        await Future<void>.delayed(const Duration(milliseconds: 80));
      }
    });

    await tester.tap(find.byKey(const Key('tool_brush')));
    await pumpFor(tester, const Duration(milliseconds: 300));
    await measure('coloring_brush', (probe) async {
      for (var i = 0; i < 60; i++) {
        final start = points[i % points.length];
        await stroke([
          for (var k = 0; k <= 25; k++)
            start + Offset(k * 3.0, (k.isEven ? -1 : 1) * 4.0),
        ], probe);
      }
    });

    // Leave the app idle so autosave timers finish before tear-down.
    debugPrint('PERF_NAV /home');
    router.go('/home');
    await pumpFor(tester, const Duration(seconds: 1));
  }, skip: !kProfileMode);
}
