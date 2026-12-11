// "Simulate trace" for the stroke editor (FR-TRC-11, ADR-068): replays a
// finger along every stroke, in order, through the app's own TraceSession,
// as the tracing tests do (test/core/tracing/trace_helpers.dart). If the
// set cannot be finished this way, a child cannot finish it either.
import 'dart:ui';

import 'package:smart_kids_doodle/core/domain/content_models.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/tracing/stroke_geometry.dart';
import 'package:smart_kids_doodle/core/tracing/trace_config.dart';
import 'package:smart_kids_doodle/core/tracing/trace_scorer.dart';
import 'package:smart_kids_doodle/core/tracing/trace_session.dart';

/// The canvas the replay runs on, as in the tracing tests.
const replayCanvas = Size(1000, 1000);

/// One simulated pointer event.
sealed class ReplayEvent {
  const ReplayEvent();
}

class ReplayDown extends ReplayEvent {
  const ReplayDown(this.at);
  final Offset at;
}

class ReplayMove extends ReplayEvent {
  const ReplayMove(this.at);
  final Offset at;
}

class ReplayUp extends ReplayEvent {
  const ReplayUp();
}

/// Steps a [TraceSession] through a finger walking each stroke start to
/// end every [spacing] px. The editor calls [step] on a timer to animate
/// it; tests call [runToEnd].
class TraceReplay {
  TraceReplay(
    StrokeSet set, {
    TraceMode mode = TraceMode.free,
    AgeBand ageBand = AgeBand.preK,
    this.spacing = 8,
  }) : session = TraceSession(
         strokes: [
           for (final s in set.strokes)
             StrokeGeometry.fromStroke(s, replayCanvas),
         ],
         config: TraceConfig.forAge(
           mode: mode,
           ageBand: ageBand,
           glyphHeightPx: replayCanvas.height * 0.75,
         ),
       );

  final TraceSession session;
  final double spacing;

  /// Stroke the finger is on; equals the stroke count when it is done.
  int _stroke = 0;
  final List<ReplayEvent> _queue = [];

  /// Where the finger is now (null when lifted).
  Offset? finger;

  bool get finished => _stroke >= session.strokes.length && _queue.isEmpty;

  /// Feeds the next event. Returns false once there is nothing left.
  bool step() {
    if (_queue.isEmpty) {
      if (_stroke >= session.strokes.length || session.isComplete) {
        _stroke = session.strokes.length;
        return false;
      }
      _queue.addAll(_eventsFor(_stroke++));
    }
    switch (_queue.removeAt(0)) {
      case ReplayDown(:final at):
        finger = at;
        session.onPointerDown(at);
      case ReplayMove(:final at):
        finger = at;
        session.onPointerMove(at);
      case ReplayUp():
        finger = null;
        session.onPointerUp();
    }
    return true;
  }

  /// Runs every event and returns the result.
  ReplayResult runToEnd() {
    while (step()) {}
    return result;
  }

  ReplayResult get result => ReplayResult(
    complete: session.isComplete,
    score: session.score(),
    progress: [
      for (var i = 0; i < session.strokes.length; i++) session.progressOf(i),
    ],
  );

  /// Down at the stroke's start, moves along it, up. The walk starts where
  /// the session expects the touch, as a child following the dots would.
  List<ReplayEvent> _eventsFor(int i) {
    final g = session.strokes[i];
    final steps = [for (var s = 0.0; s <= g.length + 0.001; s += spacing) s];
    if (g.length - steps.last > 0.5) steps.add(g.length);
    return [
      ReplayDown(g.start),
      for (final s in steps) ReplayMove(g.pointAt(s)),
      const ReplayUp(),
    ];
  }
}

class ReplayResult {
  const ReplayResult({
    required this.complete,
    required this.score,
    required this.progress,
  });

  /// The letter was finished (TraceStatus.letterDone).
  final bool complete;
  final TraceScore score;

  /// Final progress 0–1 per stroke.
  final List<double> progress;

  @override
  String toString() =>
      '${complete ? 'complete' : 'NOT complete'}, '
      'accuracy ${score.accuracy}, ${score.stars} stars, progress '
      '${progress.map((p) => p.toStringAsFixed(2)).join(' ')}';
}

/// Replays [set] at once and returns the result.
ReplayResult simulateTrace(StrokeSet set) => TraceReplay(set).runToEnd();
