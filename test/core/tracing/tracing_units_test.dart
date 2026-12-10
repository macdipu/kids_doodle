import 'package:flutter_test/flutter_test.dart';
import 'package:smart_kids_doodle/core/domain/content_models.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/tracing/path_matcher.dart';
import 'package:smart_kids_doodle/core/tracing/stroke_geometry.dart';
import 'package:smart_kids_doodle/core/tracing/trace_config.dart';
import 'package:smart_kids_doodle/core/tracing/trace_scorer.dart';
import 'package:smart_kids_doodle/core/tracing/trace_session.dart';

import 'trace_helpers.dart';

StrokeGeometry line() => StrokeGeometry.fromStroke(
  const Stroke(order: 1, points: [Offset(0.1, 0.5), Offset(0.9, 0.5)]),
  canvas,
);

void main() {
  group('StrokeGeometry', () {
    test('scales to canvas and resamples to even spacing', () {
      final g = line();
      expect(g.start, const Offset(100, 500));
      expect(g.length, closeTo(800, 1e-6));
      expect(g.end.dx, closeTo(900, 1e-6));
      for (var i = 2; i < g.points.length - 1; i++) {
        expect(g.cumulative[i] - g.cumulative[i - 1], closeTo(4, 1e-6));
      }
    });

    test('pointAt interpolates and clamps', () {
      final g = line();
      expect(g.pointAt(0), g.start);
      expect(g.pointAt(402).dx, closeTo(502, 1e-6));
      expect(g.pointAt(99999), g.end);
    });

    test('dot strokes have one point and zero length', () {
      final g = StrokeGeometry.fromStroke(
        const Stroke(order: 1, points: [Offset(0.5, 0.5)], isDot: true),
        canvas,
      );
      expect(g.isDot, isTrue);
      expect(g.length, 0);
    });
  });

  group('PathMatcher', () {
    const m = PathMatcher();

    test('never matches behind the current progress', () {
      final g = line();
      final hit = m.nearest(g, const Offset(150, 500), from: 400, window: 200);
      expect(hit.arcLen, greaterThanOrEqualTo(400));
      expect(hit.distance, greaterThan(200));
    });

    test('ignores points beyond the window', () {
      final g = line();
      final hit = m.nearest(g, const Offset(800, 500), from: 0, window: 100);
      expect(hit.arcLen, lessThanOrEqualTo(100 + 4));
    });
  });

  group('TraceScorer', () {
    const s = TraceScorer();
    TraceScore score(double cov, int inside, int total, [TraceMode? mode]) =>
        s.score(
          strokeProgress: [cov],
          insideSamples: inside,
          totalSamples: total,
          mode: mode ?? TraceMode.free,
        );

    test('star thresholds: <50 = 1, 50-79 = 2, >=80 = 3', () {
      expect(TraceScorer.starsFor(49), 1);
      expect(TraceScorer.starsFor(50), 2);
      expect(TraceScorer.starsFor(79), 2);
      expect(TraceScorer.starsFor(80), 3);
    });

    test('accuracy = 100 * coverage * (0.4 + 0.6 * precision)', () {
      expect(score(1, 10, 10).accuracy, 100);
      expect(score(1, 5, 10).accuracy, 70);
      expect(score(0.5, 10, 10).accuracy, 50);
      expect(score(1, 0, 10).accuracy, 40);
    });

    test('dot-guide always gives 3 stars', () {
      expect(score(1, 0, 10, TraceMode.dotGuide).stars, 3);
    });
  });

  group('TraceConfig tolerance', () {
    double tol(
      AgeBand a, {
      InputKind i = InputKind.touch,
      bool curved = false,
    }) => TraceConfig.forAge(
      mode: TraceMode.free,
      ageBand: a,
      glyphHeightPx: 1000,
      input: i,
      curvedScript: curved,
    ).tolerancePx;

    test('by age band, input and script', () {
      expect(tol(AgeBand.toddler), closeTo(100, 1e-9));
      expect(tol(AgeBand.preK), closeTo(80, 1e-9));
      expect(tol(AgeBand.kinder), closeTo(50, 1e-9));
      expect(tol(AgeBand.kinder, i: InputKind.mouse), closeTo(70, 1e-9));
      expect(tol(AgeBand.kinder, curved: true), closeTo(60, 1e-9));
    });
  });

  group('TraceSession', () {
    TraceSession session(List<Stroke> strokes, {bool order = true}) =>
        TraceSession(
          strokes: [
            for (final s in strokes) StrokeGeometry.fromStroke(s, canvas),
          ],
          config: TraceConfig(
            mode: TraceMode.free,
            tolerancePx: 40,
            enforceOrder: order,
          ),
        );

    const h = Stroke(order: 1, points: [Offset(0.1, 0.2), Offset(0.9, 0.2)]);
    const v = Stroke(order: 2, points: [Offset(0.5, 0.5), Offset(0.5, 0.9)]);

    test('lifting keeps progress; resume must start at the progress point', () {
      final s = session([h]);
      final g = s.strokes.first;
      final pts = walk(g);
      s.onPointerDown(pts.first);
      for (final p in pts.take(pts.length ~/ 2)) {
        s.onPointerMove(p);
      }
      s.onPointerUp();
      final half = s.progressOf(0);
      expect(half, greaterThan(0.4));
      expect(s.status, TraceStatus.idle);

      s.onPointerDown(pts.first); // back at the start: too far from progress
      expect(s.status, TraceStatus.idle);

      s.onPointerDown(s.startTarget);
      expect(s.status, TraceStatus.tracing);
      for (final p in pts.skip(pts.length ~/ 2)) {
        s.onPointerMove(p);
      }
      expect(s.isComplete, isTrue);
    });

    test('off-path moves draw nothing and raise a cue', () {
      final s = session([h]);
      s.onPointerDown(s.strokes.first.start);
      s.onPointerMove(const Offset(300, 700));
      expect(s.offPath, isTrue);
      expect(s.cue, TraceCue.offPath);
      expect(s.ink.first, isEmpty);
    });

    test('touching a later stroke first is ignored with a gentle cue', () {
      final s = session([h, v]);
      s.onPointerDown(const Offset(500, 500));
      expect(s.status, TraceStatus.idle);
      expect(s.cue, TraceCue.wrongStroke);
    });

    test('with enforceOrder off, any unfinished stroke can start', () {
      final s = session([h, v], order: false);
      s.onPointerDown(const Offset(500, 500));
      expect(s.status, TraceStatus.tracing);
      expect(s.activeStroke, 1);
    });

    test('a dot stroke completes with a tap', () {
      final s = session([
        const Stroke(order: 1, points: [Offset(0.5, 0.5)], isDot: true),
      ]);
      s.onPointerDown(const Offset(510, 505));
      expect(s.isComplete, isTrue);
    });

    test('snap mode draws the path point, not the finger point', () {
      final g = StrokeGeometry.fromStroke(h, canvas);
      final s = TraceSession(
        strokes: [g],
        config: const TraceConfig(mode: TraceMode.dotGuide, tolerancePx: 40),
      );
      s.onPointerDown(g.start);
      s.onPointerMove(g.pointAt(100) + const Offset(0, 20));
      expect(s.ink.first.last.dy, closeTo(200, 1e-6));
    });
  });
}
