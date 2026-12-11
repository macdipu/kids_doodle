import 'package:smart_kids_doodle/core/tracing/stroke_animator.dart';
import 'package:smart_kids_doodle/core/tracing/stroke_geometry.dart';

/// One moment of a word's Watch animation.
class WordFrame {
  const WordFrame({
    required this.letter,
    required this.frame,
    required this.finished,
  });

  /// Index of the letter on the board.
  final int letter;

  /// That letter's strokes and hand.
  final AnimFrame frame;

  /// True once the last letter is fully written.
  final bool finished;
}

/// Watch step for a word (FR-CNT-01, FR-TRC-02): the hand writes each
/// letter's strokes on the board in turn, the way the word is traced. After
/// a letter it rests for [letterPause] seconds with that letter finished,
/// then the board shows the next one. Pure and time-driven, like
/// [StrokeAnimator]; a single letter behaves exactly like one.
class WordAnimator {
  WordAnimator(
    List<List<StrokeGeometry>> letters, {
    double speed = 300,
    double gap = 0.3,
    this.letterPause = 0.7,
  }) : letters = [
         for (final l in letters) StrokeAnimator(l, speed: speed, gap: gap),
       ];

  final List<StrokeAnimator> letters;

  /// Rest between letters, in seconds.
  final double letterPause;

  double get totalSeconds {
    var t = 0.0;
    for (var i = 0; i < letters.length; i++) {
      t += letters[i].totalSeconds + (i < letters.length - 1 ? letterPause : 0);
    }
    return t;
  }

  /// Second at which letter [index] starts to be written.
  double startOf(int index) {
    var t = 0.0;
    for (var i = 0; i < index && i < letters.length; i++) {
      t += letters[i].totalSeconds + letterPause;
    }
    return t;
  }

  WordFrame frameAt(double seconds) {
    // Past the end (summed durations can round just short of it): the last
    // letter is fully written.
    var t = seconds < 0
        ? 0.0
        : seconds >= totalSeconds
        ? double.infinity
        : seconds;
    for (var i = 0; i < letters.length; i++) {
      final a = letters[i];
      final last = i == letters.length - 1;
      // During the pause the letter stays finished on the board.
      if (last || t < a.totalSeconds + letterPause) {
        final frame = a.frameAt(t);
        return WordFrame(
          letter: i,
          frame: frame,
          finished: last && frame.finished,
        );
      }
      t -= a.totalSeconds + letterPause;
    }
    return const WordFrame(
      letter: 0,
      frame: AnimFrame(drawn: [], done: [], hand: null, finished: true),
      finished: true,
    );
  }
}
