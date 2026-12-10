import 'dart:math';

import 'package:smart_kids_doodle/core/drawing/draw_stroke.dart';

/// Replays a drawing in the order it was made, 2x speed by default
/// (FR-DRW-05). Long pauses are shortened so the replay never sits idle.
class ReplayPlayer {
  ReplayPlayer(this.document, {this.speed = 2, this.maxGapMs = 300}) {
    // Time removed so far: the lead-in before the first stroke, then any long
    // pauses, so the replay starts and never idles.
    final lead = document.strokes.isEmpty ? 0 : document.strokes.first.startMs;
    var shift = lead;
    var previousEnd = lead;
    for (final s in document.strokes) {
      final gap = s.startMs - previousEnd;
      if (gap > maxGapMs) shift += gap - maxGapMs;
      _shifts.add(shift);
      previousEnd = s.endMs;
    }
    totalMs = document.strokes.isEmpty
        ? 0
        : document.strokes.last.endMs - _shifts.last;
  }

  final DrawingDocument document;
  final double speed;
  final int maxGapMs;
  final _shifts = <int>[];

  /// Length of the replay in drawing time (before dividing by [speed]).
  late final int totalMs;

  /// Real time the replay takes.
  Duration get duration => Duration(milliseconds: (totalMs / speed).ceil());

  /// The strokes visible [elapsed] into the replay; the stroke being drawn
  /// at that moment is cut short.
  List<DrawStroke> strokesAt(Duration elapsed) {
    final t = elapsed.inMilliseconds * speed;
    final out = <DrawStroke>[];
    for (var i = 0; i < document.strokes.length; i++) {
      final s = document.strokes[i];
      final shift = _shifts[i];
      if (s.startMs - shift > t) break;
      if (s.endMs - shift <= t) {
        out.add(s);
        continue;
      }
      final n = max(1, s.times.where((x) => x - shift <= t).length);
      out.add(
        s.copyWith(
          points: s.points.sublist(0, n),
          times: s.times.sublist(0, n),
          pressures: s.pressures?.sublist(0, n),
        ),
      );
      break;
    }
    return out;
  }
}
