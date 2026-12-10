import 'package:flutter_test/flutter_test.dart';
import 'package:smart_kids_doodle/core/domain/content_models.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/tracing/stroke_geometry.dart';
import 'package:smart_kids_doodle/core/tracing/trace_config.dart';
import 'package:smart_kids_doodle/core/tracing/trace_hint.dart';
import 'package:smart_kids_doodle/core/tracing/trace_session.dart';

import 'trace_helpers.dart';

StrokeGeometry line() => StrokeGeometry.fromStroke(
  const Stroke(order: 1, points: [Offset(0.1, 0.5), Offset(0.9, 0.5)]),
  canvas,
);

void main() {
  group('TraceHint.handAt', () {
    test('starts at the progress point and ends at the stroke end', () {
      final g = line();
      expect(TraceHint.handAt(g, 0, 0).dx, closeTo(100, 0.01));
      expect(
        TraceHint.handAt(g, 0, TraceHint.travelSeconds).dx,
        closeTo(900, 0.01),
      );
      // Resuming halfway: it starts from where the child stopped.
      expect(TraceHint.handAt(g, 400, 0).dx, closeTo(500, 0.01));
    });

    test('moves forward only, rests at the end, then repeats', () {
      final g = line();
      var last = 0.0;
      for (var t = 0.0; t <= TraceHint.travelSeconds; t += 0.1) {
        final x = TraceHint.handAt(g, 0, t).dx;
        expect(x, greaterThanOrEqualTo(last - 1e-9));
        last = x;
      }
      // During the pause it stays put; the next cycle begins again.
      expect(
        TraceHint.handAt(g, 0, TraceHint.travelSeconds + 0.3).dx,
        closeTo(900, 0.01),
      );
      expect(
        TraceHint.handAt(g, 0, TraceHint.cycleSeconds).dx,
        closeTo(100, 0.01),
      );
    });

    test('a dot stays on its dot', () {
      final dot = StrokeGeometry.fromStroke(
        const Stroke(order: 1, points: [Offset(0.3, 0.3)], isDot: true),
        canvas,
      );
      expect(TraceHint.handAt(dot, 0, 1.2), const Offset(300, 300));
    });
  });

  group('guided modes', () {
    TraceConfig cfg(TraceMode m) =>
        TraceConfig.forAge(mode: m, ageBand: AgeBand.preK, glyphHeightPx: 750);

    test('dot and arrow guide hint; free and memory do not', () {
      expect(cfg(TraceMode.dotGuide).guided, isTrue);
      expect(cfg(TraceMode.arrowGuide).guided, isTrue);
      expect(cfg(TraceMode.free).guided, isFalse);
      expect(cfg(TraceMode.memory).guided, isFalse);
      expect(cfg(TraceMode.dotGuide).idleHintSeconds, 5);
    });

    test('only dot guide snaps ink to the path', () {
      expect(cfg(TraceMode.dotGuide).snap, isTrue);
      expect(cfg(TraceMode.arrowGuide).snap, isFalse);
    });
  });

  test('the hint continues from the progress of the active stroke', () {
    final g = line();
    final s = TraceSession(
      strokes: [g],
      config: TraceConfig.forAge(
        mode: TraceMode.arrowGuide,
        ageBand: AgeBand.preK,
        glyphHeightPx: 750,
      ),
    );
    expect(s.activeArc, 0);
    s.onPointerDown(g.start);
    for (final p in walk(g).take(40)) {
      s.onPointerMove(p);
    }
    s.onPointerUp();
    expect(s.activeArc, greaterThan(150));
    final hand = TraceHint.handAt(g, s.activeArc, 0);
    expect(hand.dx, closeTo(g.pointAt(s.activeArc).dx, 0.5));
  });
}
