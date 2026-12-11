import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_kids_doodle/core/content/content_repository.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/tracing/memory_trace.dart';
import 'package:smart_kids_doodle/core/tracing/stroke_geometry.dart';
import 'package:smart_kids_doodle/core/tracing/trace_config.dart';
import 'package:smart_kids_doodle/core/tracing/trace_session.dart';

import '../content/content_repository_test.dart' show DiskPackAssets;
import 'trace_helpers.dart';

/// Trace from memory (FR-TRC-06, ADR-050): the show-then-hide timeline, the
/// 1 s hint, and free-trace scoring with the memory tolerance.
void main() {
  late ContentRepository repo;
  setUpAll(() async => repo = await ContentRepository.load(DiskPackAssets()));

  List<StrokeGeometry> strokesOf(String cardId) => [
    for (final s in repo.strokes(cardId)!.strokes)
      StrokeGeometry.fromStroke(s, canvas),
  ];

  TraceSession build(String cardId, TraceMode mode) => TraceSession(
    strokes: strokesOf(cardId),
    config: TraceConfig.forAge(
      mode: mode,
      ageBand: AgeBand.kinder,
      glyphHeightPx: 750,
    ),
  );

  void traceAll(TraceSession s, {double Function(int)? wobble}) {
    for (final g in s.strokes) {
      final pts = walk(g, wobble: wobble);
      s.onPointerDown(s.startTarget);
      pts.forEach(s.onPointerMove);
      s.onPointerUp();
    }
  }

  group('MemoryTrace timeline', () {
    test('shows the letter, then hides it', () {
      final m = MemoryTrace(strokesOf('latin_A'));
      expect(m.inIntro, isTrue);
      expect(m.guideVisible, isTrue);
      expect(m.introFrame!.finished, isFalse);
      expect(
        m.introSeconds,
        closeTo(m.animator.totalSeconds + MemoryTrace.holdSeconds, 1e-9),
      );

      // Mid-hold: every stroke is written and the letter is still up.
      m.advance(m.animator.totalSeconds + MemoryTrace.holdSeconds / 2);
      expect(m.introFrame!.finished, isTrue);
      expect(m.guideVisible, isTrue);

      m.advance(MemoryTrace.holdSeconds);
      expect(m.inIntro, isFalse);
      expect(m.introFrame, isNull);
      expect(m.guideVisible, isFalse);
    });

    test('a hint is ignored during the show', () {
      final m = MemoryTrace(strokesOf('latin_A'));
      expect(m.showHint(), isFalse);
      expect(m.hintOn, isFalse);
    });

    test('a hint flashes the guide for 1 s', () {
      final m = MemoryTrace(strokesOf('latin_A'))..advance(60);
      expect(MemoryTrace.hintSeconds, 1);
      expect(m.showHint(), isTrue);
      expect(m.guideVisible, isTrue);
      m.advance(0.99);
      expect(m.guideVisible, isTrue);
      m.advance(0.02);
      expect(m.guideVisible, isFalse);

      // Pressing again restarts it; hideHint ends it early.
      m
        ..showHint()
        ..advance(0.5)
        ..showHint()
        ..advance(0.9);
      expect(m.hintOn, isTrue);
      m.hideHint();
      expect(m.hintOn, isFalse);
    });
  });

  group('memory tolerance', () {
    test('memory trace adds 3% of glyph height', () {
      double tol(TraceMode mode, AgeBand band) => TraceConfig.forAge(
        mode: mode,
        ageBand: band,
        glyphHeightPx: 1000,
      ).tolerancePx;
      expect(tol(TraceMode.memory, AgeBand.kinder), closeTo(80, 1e-9));
      expect(tol(TraceMode.free, AgeBand.kinder), closeTo(50, 1e-9));
      expect(tol(TraceMode.memory, AgeBand.preK), closeTo(110, 1e-9));
    });

    test('memory mode is not guided: no idle hand, no snapping', () {
      final c = TraceConfig.forAge(
        mode: TraceMode.memory,
        ageBand: AgeBand.kinder,
        glyphHeightPx: 750,
      );
      expect(c.guided, isFalse);
      expect(c.snap, isFalse);
    });
  });

  final cards = [
    for (var i = 0; i < 26; i++) 'latin_${String.fromCharCode(65 + i)}',
    for (var d = 0; d <= 9; d++) 'latin_$d',
  ];

  for (final id in cards) {
    group('$id from memory', () {
      test('a good trace from memory scores 3 stars', () {
        // Drifting 45 px either side (6% of glyph height): a letter written
        // without a guide. Within the memory tolerance, outside free trace's.
        double wobble(int i) => i.isEven ? 45 : -45;
        final s = build(id, TraceMode.memory);
        traceAll(s, wobble: wobble);
        expect(s.isComplete, isTrue);
        expect(s.score().stars, 3);
        expect(s.score().accuracy, greaterThanOrEqualTo(90));

        // With free trace's kinder tolerance the same hand gets nowhere.
        final guided = build(id, TraceMode.free);
        traceAll(guided, wobble: wobble);
        expect(guided.isComplete, isFalse);
      });

      test('a scribble scores low', () {
        final s = build(id, TraceMode.memory);
        final rnd = math.Random(7);
        s.onPointerDown(s.startTarget);
        for (var i = 0; i < 400; i++) {
          s.onPointerMove(
            Offset(rnd.nextDouble() * 1000, rnd.nextDouble() * 1000),
          );
        }
        s.onPointerUp();
        // A long scribble may stumble along a one-stroke letter (O, S), but
        // nearly every sample is off the path, so it still earns one star.
        expect(s.score().stars, 1);
        expect(s.score().accuracy, lessThan(50));
      });
    });
  }
}
