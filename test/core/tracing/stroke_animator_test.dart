import 'package:flutter_test/flutter_test.dart';
import 'package:smart_kids_doodle/core/domain/content_models.dart';
import 'package:smart_kids_doodle/core/tracing/stroke_animator.dart';
import 'package:smart_kids_doodle/core/tracing/stroke_geometry.dart';

import 'trace_helpers.dart';

StrokeGeometry stroke(List<Offset> pts, {bool dot = false}) =>
    StrokeGeometry.fromStroke(
      Stroke(order: 1, points: pts, isDot: dot),
      canvas,
    );

void main() {
  // Two 300 px strokes at 300 px/s with a 0.3 s gap: total 2.3 s.
  final a = stroke(const [Offset(0.1, 0.2), Offset(0.4, 0.2)]);
  final b = stroke(const [Offset(0.1, 0.6), Offset(0.4, 0.6)]);
  final anim = StrokeAnimator([a, b]);

  test('total duration covers every stroke plus the gaps', () {
    expect(anim.totalSeconds, closeTo(2.3, 1e-6));
  });

  test('the hand writes strokes in order at the set speed', () {
    final f = anim.frameAt(0.5);
    expect(f.drawn[0], closeTo(150, 1e-6));
    expect(f.drawn[1], 0);
    expect(f.hand!.dx, closeTo(250, 1e-6)); // 100 + 150
    expect(f.finished, isFalse);
  });

  test('during the gap the first stroke is done and the hand waits', () {
    final f = anim.frameAt(1.1);
    expect(f.done, [true, false]);
    expect(f.drawn[0], closeTo(300, 1e-6));
    expect(f.hand, a.end);
  });

  test('second stroke draws after the gap; the end is marked finished', () {
    expect(anim.frameAt(1.6).drawn[1], closeTo(90, 1e-6));
    final end = anim.frameAt(5);
    expect(end.finished, isTrue);
    expect(end.hand, isNull);
    expect(end.done, [true, true]);
  });

  test('a dot takes a short beat and counts as done afterwards', () {
    final dot = stroke(const [Offset(0.5, 0.5)], dot: true);
    final d = StrokeAnimator([dot]);
    expect(d.totalSeconds, closeTo(0.3, 1e-9));
    expect(d.frameAt(0.1).done, [false]);
    expect(d.frameAt(1).done, [true]);
  });

  test('pointsUpTo returns a partial path ending at the arc length', () {
    final pts = a.pointsUpTo(100);
    expect(pts.first, a.start);
    expect(pts.last.dx, closeTo(200, 1e-6));
  });
}
