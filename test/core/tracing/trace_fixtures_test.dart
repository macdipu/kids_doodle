import 'package:flutter_test/flutter_test.dart';
import 'package:smart_kids_doodle/core/content/content_repository.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/tracing/stroke_geometry.dart';
import 'package:smart_kids_doodle/core/tracing/trace_config.dart';
import 'package:smart_kids_doodle/core/tracing/trace_session.dart';

import '../content/content_repository_test.dart' show DiskPackAssets;
import 'trace_helpers.dart';

/// Replays simulated finger traces (good, sloppy, wrong order, reversed)
/// against every shipped stroke set (docs/TRACING_ENGINE.md → Tests).
void main() {
  late ContentRepository repo;
  setUpAll(() async => repo = await ContentRepository.load(DiskPackAssets()));

  TraceSession build(String cardId) => TraceSession(
    strokes: [
      for (final s in repo.strokes(cardId)!.strokes)
        StrokeGeometry.fromStroke(s, canvas),
    ],
    config: TraceConfig.forAge(
      mode: TraceMode.free,
      ageBand: AgeBand.preK,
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

  final letters = [
    for (var i = 0; i < 26; i++) 'latin_${String.fromCharCode(65 + i)}',
    for (var i = 0; i < 26; i++) 'latin_lower_${String.fromCharCode(97 + i)}',
    for (var d = 0; d <= 9; d++) 'latin_$d',
    for (final s in [
      'circle',
      'square',
      'triangle',
      'star',
      'heart',
      'diamond',
      'oval',
      'rectangle',
      'pentagon',
      'hexagon',
      'crescent',
      'cross',
    ])
      'shapes_$s',
  ];

  for (final id in letters) {
    group(id, () {
      test('good trace completes with 3 stars', () {
        final s = build(id);
        traceAll(s, wobble: (i) => i.isEven ? 6 : -6);
        expect(s.isComplete, isTrue);
        expect(s.score().stars, 3);
        expect(s.score().accuracy, greaterThanOrEqualTo(95));
      });

      test('sloppy trace (half the samples off the path) scores lower', () {
        final good = build(id)..let((s) => traceAll(s));
        final sloppy = build(id);
        traceAll(sloppy, wobble: (i) => i.isEven ? 0 : 400);
        expect(sloppy.isComplete, isTrue);
        expect(sloppy.score().accuracy, lessThan(good.score().accuracy));
        expect(sloppy.score().stars, lessThan(3));
      });

      test('wrong order: starting a later stroke is ignored', () {
        final s = build(id);
        if (s.strokes.length < 2) return;
        final tol = s.config.tolerancePx;
        final second = s.strokes[1].start;
        if ((second - s.strokes[0].start).distance <= tol)
          return; // shared apex
        s.onPointerDown(second);
        expect(s.status, TraceStatus.idle);
        expect(s.progressOf(1), 0);
      });

      test('reversed direction makes no progress', () {
        final s = build(id);
        final g = s.strokes.first;
        if ((g.end - g.start).distance <= s.config.tolerancePx) return; // loops
        s.onPointerDown(g.end);
        walk(g, reversed: true).forEach(s.onPointerMove);
        expect(s.progressOf(0), 0);
        expect(s.isComplete, isFalse);
      });
    });
  }
}

extension on TraceSession {
  void let(void Function(TraceSession) f) => f(this);
}
