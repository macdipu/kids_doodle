import 'dart:ui';

import 'package:smart_kids_doodle/core/tracing/path_matcher.dart';
import 'package:smart_kids_doodle/core/tracing/stroke_geometry.dart';
import 'package:smart_kids_doodle/core/tracing/trace_config.dart';
import 'package:smart_kids_doodle/core/tracing/trace_scorer.dart';

enum TraceStatus { idle, tracing, letterDone }

/// One-shot signals the UI/audio layer can react to.
enum TraceCue { none, offPath, wrongStroke, strokeDone, letterDone }

/// Pure-Dart tracing state machine. The widget layer feeds pointer events
/// and paints [ink]; nothing here imports Flutter widgets.
class TraceSession {
  TraceSession({
    required this.strokes,
    required this.config,
    this.matcher = const PathMatcher(),
    this.scorer = const TraceScorer(),
  }) : _progress = List.filled(strokes.length, 0),
       _done = List.filled(strokes.length, false),
       ink = [for (final _ in strokes) <Offset>[]];

  final List<StrokeGeometry> strokes;
  final TraceConfig config;
  final PathMatcher matcher;
  final TraceScorer scorer;

  final List<double> _progress; // arc length per stroke
  final List<bool> _done;
  final List<List<Offset>> ink;

  TraceStatus status = TraceStatus.idle;
  TraceCue cue = TraceCue.none;

  /// Stroke the child is on (or about to start).
  int activeStroke = 0;
  bool offPath = false;

  int _inside = 0;
  int _total = 0;

  /// Progress 0..1 of [stroke].
  double progressOf(int stroke) {
    final len = strokes[stroke].length;
    return _done[stroke] ? 1 : (len == 0 ? 0 : _progress[stroke] / len);
  }

  /// Arc length already done on the active stroke.
  double get activeArc => _progress[activeStroke];

  /// Where the next touch must begin: the active stroke's progress point.
  Offset get startTarget =>
      strokes[activeStroke].pointAt(_progress[activeStroke]);

  void onPointerDown(Offset p) {
    cue = TraceCue.none;
    offPath = false;
    if (status == TraceStatus.letterDone) return;

    final candidates = config.enforceOrder
        ? [activeStroke]
        : [
            for (var i = 0; i < strokes.length; i++)
              if (!_done[i]) i,
          ];
    int? pick;
    var bestD = double.infinity;
    for (final i in candidates) {
      final d = (strokes[i].pointAt(_progress[i]) - p).distance;
      if (d <= config.tolerancePx && d < bestD) {
        pick = i;
        bestD = d;
      }
    }
    if (pick == null) {
      // Touching another stroke's start is a wrong-order cue; anything else
      // is simply ignored (nothing is drawn off the path).
      final wrong = [
        for (var i = 0; i < strokes.length; i++)
          if (!_done[i] && i != activeStroke) i,
      ].any((i) => (strokes[i].start - p).distance <= config.tolerancePx);
      if (wrong) cue = TraceCue.wrongStroke;
      return;
    }
    activeStroke = pick;
    status = TraceStatus.tracing;
    if (strokes[pick].isDot) _completeStroke(pick);
  }

  void onPointerMove(Offset p) {
    if (status != TraceStatus.tracing) return;
    cue = TraceCue.none;
    final i = activeStroke;
    final g = strokes[i];
    final hit = matcher.nearest(
      g,
      p,
      from: _progress[i],
      window: g.length * 0.15,
    );
    final inside = hit.distance <= config.tolerancePx;
    _total++;
    if (!inside) {
      offPath = true;
      cue = TraceCue.offPath;
      return;
    }
    _inside++;
    offPath = false;
    if (hit.arcLen > _progress[i]) _progress[i] = hit.arcLen; // forward only
    ink[i].add(config.snap ? hit.point : p);
    if (_progress[i] / g.length >= config.completeAt) _completeStroke(i);
  }

  /// Lifting keeps progress; the next touch must start at the progress point.
  void onPointerUp() {
    if (status == TraceStatus.tracing) status = TraceStatus.idle;
    offPath = false;
  }

  void _completeStroke(int i) {
    _done[i] = true;
    _progress[i] = strokes[i].length;
    if (!strokes[i].isDot) ink[i].add(strokes[i].end);
    final next = _done.indexOf(false);
    if (next == -1) {
      status = TraceStatus.letterDone;
      cue = TraceCue.letterDone;
    } else {
      status = TraceStatus.idle;
      activeStroke = next;
      cue = TraceCue.strokeDone;
    }
  }

  bool get isComplete => status == TraceStatus.letterDone;

  /// Accuracy and stars so far; meaningful once [isComplete].
  TraceScore score() => scorer.score(
    strokeProgress: [for (var i = 0; i < strokes.length; i++) progressOf(i)],
    insideSamples: _inside,
    totalSamples: _total,
    mode: config.mode,
  );
}
