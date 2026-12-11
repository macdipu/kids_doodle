import 'package:smart_kids_doodle/core/tracing/stroke_animator.dart';
import 'package:smart_kids_doodle/core/tracing/stroke_geometry.dart';

/// Trace from memory (FR-TRC-06, ADR-050): when and how the guide shows.
///
/// First the letter is shown and a hand writes it ([introFrame]); after a
/// short hold the guide disappears and the child writes the letter on a
/// blank board. A hint flashes the guide for [hintSeconds]. Scoring is the
/// free-trace scoring (`TraceSession` in `TraceMode.memory`); this class
/// only keeps the timeline. Pure and driven by elapsed seconds, so it is
/// tested without a clock.
class MemoryTrace {
  MemoryTrace(List<StrokeGeometry> strokes)
    : animator = StrokeAnimator(strokes, speed: introSpeed);

  /// Hand speed while the letter is shown, px/s. A little quicker than the
  /// Watch step (300), since the child has already watched it there.
  static const double introSpeed = 400;

  /// How long the finished letter stays up before it disappears.
  static const double holdSeconds = 0.8;

  /// How long a hint shows the guide (FR-TRC-06 acceptance: 1 s).
  static const double hintSeconds = 1;

  final StrokeAnimator animator;

  double _intro = 0;
  double _hintLeft = 0;

  /// Seconds the whole show (writing plus hold) takes.
  double get introSeconds => animator.totalSeconds + holdSeconds;

  /// True while the letter is being shown; the child waits.
  bool get inIntro => _intro < introSeconds;

  /// True while a hint is flashing.
  bool get hintOn => _hintLeft > 0;

  /// Whether the guide (the letter's outline) is on the board right now.
  bool get guideVisible => inIntro || hintOn;

  /// What the hand has written so far, or null once the show is over.
  AnimFrame? get introFrame => inIntro ? animator.frameAt(_intro) : null;

  /// Moves the timeline on by [seconds].
  void advance(double seconds) {
    if (inIntro) _intro += seconds;
    if (_hintLeft > 0) _hintLeft = (_hintLeft - seconds).clamp(0, hintSeconds);
  }

  /// Flashes the guide for [hintSeconds]; pressing again restarts it.
  /// Ignored during the show, when the guide is up anyway. Returns whether a
  /// hint started.
  bool showHint() {
    if (inIntro) return false;
    _hintLeft = hintSeconds;
    return true;
  }

  /// Ends a hint early (e.g. when the letter is finished).
  void hideHint() => _hintLeft = 0;
}
