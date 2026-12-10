import 'dart:ui';

import 'package:smart_kids_doodle/core/tracing/stroke_geometry.dart';

class AnimFrame {
  const AnimFrame({
    required this.drawn,
    required this.done,
    required this.hand,
    required this.finished,
  });

  /// Arc length drawn so far, per stroke.
  final List<double> drawn;

  /// Whether each stroke has been fully written (also true for dots).
  final List<bool> done;

  /// Where the hand is; null when finished.
  final Offset? hand;
  final bool finished;
}

/// Watch step: a hand walks the strokes in order at [speed] px/s
/// (docs/TRACING_ENGINE.md → StrokeAnimator). Pure and time-driven so it is
/// trivial to test; the widget layer just feeds it elapsed seconds.
class StrokeAnimator {
  StrokeAnimator(this.strokes, {this.speed = 300, this.gap = 0.3});

  final List<StrokeGeometry> strokes;
  final double speed;

  /// Pause between strokes, in seconds.
  final double gap;

  static const _dotSeconds = 0.3;

  double _duration(StrokeGeometry g) =>
      g.isDot ? _dotSeconds : g.length / speed;

  double get totalSeconds {
    var t = 0.0;
    for (var i = 0; i < strokes.length; i++) {
      t += _duration(strokes[i]) + (i < strokes.length - 1 ? gap : 0);
    }
    return t;
  }

  AnimFrame frameAt(double seconds) {
    final drawn = List<double>.filled(strokes.length, 0);
    final done = List<bool>.filled(strokes.length, false);
    var t = seconds;
    for (var i = 0; i < strokes.length; i++) {
      final g = strokes[i];
      final d = _duration(g);
      if (t >= d) {
        drawn[i] = g.length;
        done[i] = true;
        t -= d;
        if (i < strokes.length - 1) {
          if (t < gap) {
            return AnimFrame(
              drawn: drawn,
              done: done,
              hand: g.end,
              finished: false,
            );
          }
          t -= gap;
        }
        continue;
      }
      drawn[i] = g.isDot ? 0 : t * speed;
      return AnimFrame(
        drawn: drawn,
        done: done,
        hand: g.pointAt(drawn[i]),
        finished: false,
      );
    }
    return AnimFrame(drawn: drawn, done: done, hand: null, finished: true);
  }
}
