import 'package:flutter_test/flutter_test.dart';
import 'package:smart_kids_doodle/core/domain/content_models.dart';
import 'package:smart_kids_doodle/core/tracing/stroke_animator.dart';
import 'package:smart_kids_doodle/core/tracing/stroke_geometry.dart';
import 'package:smart_kids_doodle/core/tracing/word_animator.dart';

import 'trace_helpers.dart';

StrokeGeometry stroke(List<Offset> pts) =>
    StrokeGeometry.fromStroke(Stroke(order: 1, points: pts), canvas);

void main() {
  // Letter 1: one 300 px stroke (1 s). Letter 2: two 300 px strokes with a
  // 0.3 s gap (2.3 s). A 0.7 s rest between letters: total 4 s.
  final a = stroke(const [Offset(0.1, 0.2), Offset(0.4, 0.2)]);
  final b = stroke(const [Offset(0.1, 0.6), Offset(0.4, 0.6)]);
  final word = WordAnimator([
    [a],
    [a, b],
  ]);

  test('total covers every letter plus the rests between them', () {
    expect(word.totalSeconds, closeTo(4, 1e-6));
    expect(word.startOf(0), 0);
    expect(word.startOf(1), closeTo(1.7, 1e-6));
  });

  test('the first letter is written first', () {
    final f = word.frameAt(0.5);
    expect(f.letter, 0);
    expect(f.frame.drawn.single, closeTo(150, 1e-6));
    expect(f.finished, isFalse);
  });

  test('during the rest the finished letter stays on the board', () {
    final f = word.frameAt(1.4);
    expect(f.letter, 0);
    expect(f.frame.done, [true]);
    expect(f.frame.hand, isNull);
    expect(f.finished, isFalse);
  });

  test('then the next letter starts from nothing', () {
    final f = word.frameAt(1.7 + 0.5);
    expect(f.letter, 1);
    expect(f.frame.drawn[0], closeTo(150, 1e-6));
    expect(f.frame.drawn[1], 0);
  });

  test('the end is finished on the last letter, past it too', () {
    for (final t in [4.0, 9.0]) {
      final f = word.frameAt(t);
      expect(f.letter, 1);
      expect(f.finished, isTrue);
      expect(f.frame.done, [true, true]);
    }
  });

  test('one letter behaves like a plain stroke animator', () {
    final one = WordAnimator([
      [a, b],
    ]);
    final plain = StrokeAnimator([a, b]);
    expect(one.totalSeconds, plain.totalSeconds);
    for (final t in [0.0, 0.5, 1.1, 1.6, 2.3]) {
      final f = one.frameAt(t);
      expect(f.letter, 0);
      final drawn = plain.frameAt(t).drawn;
      for (var i = 0; i < drawn.length; i++) {
        expect(f.frame.drawn[i], closeTo(drawn[i], 1e-6));
      }
      expect(f.finished, t >= plain.totalSeconds);
    }
  });
}
