import 'package:flutter_test/flutter_test.dart';
import 'package:smart_kids_doodle/core/tracing/trace_scorer.dart';
import 'package:smart_kids_doodle/features/trace/trace_controller.dart';

void main() {
  test('a word scores the mean of its letters', () {
    const one = TraceScore(accuracy: 90, stars: 3);
    expect(TraceController.wordScore([one]), same(one));
    final s = TraceController.wordScore(const [
      TraceScore(accuracy: 90, stars: 3),
      TraceScore(accuracy: 60, stars: 2),
      TraceScore(accuracy: 30, stars: 1),
    ]);
    expect(s.accuracy, 60);
    expect(s.stars, 2);
  });
}
