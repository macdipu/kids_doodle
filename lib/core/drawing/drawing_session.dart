import 'dart:math';
import 'dart:ui';

import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/drawing/draw_stroke.dart';

/// The drawing pad's state: strokes, tool choices, undo/redo (FR-DRW-05) and
/// mirror mode (FR-DRW-02). Pure Dart; the controller feeds pointer events.
class DrawingSession {
  DrawingSession({
    DrawingDocument? document,
    int Function()? nowMs,
    Random? random,
  }) : _random = random ?? Random(),
       _background = document?.background ?? 'white',
       _aspect = document?.aspect ?? 1,
       _strokes = [...?document?.strokes] {
    _depth = min(_strokes.length, undoLimit);
    final clock = Stopwatch()..start();
    // New strokes continue after the last saved one, with a short pause, so
    // a resumed drawing replays in order.
    final base = _strokes.isEmpty ? 0 : _strokes.last.endMs + 400;
    _nowMs = nowMs ?? () => base + clock.elapsedMilliseconds;
  }

  static const undoLimit = 50;

  final Random _random;
  late final int Function() _nowMs;
  String _background;
  double _aspect;
  final List<DrawStroke> _strokes;
  final List<DrawStroke> _redo = [];
  int _depth = 0;

  // Tool choices.
  BrushType brush = BrushType.crayon;
  int color = 0xFFE53935;

  /// Fraction of the canvas width.
  double width = 0.02;

  /// Stamp brush shape.
  String shape = 'star';
  bool mirror = false;

  // The stroke being drawn.
  final List<Offset> _points = [];
  final List<int> _times = [];
  final List<double> _pressures = [];
  bool _hasPressure = false;
  int _seed = 0;

  String get background => _background;

  /// Canvas width / height (ADR-066). Points run 0..1 across and
  /// 0..1/[aspect] down.
  double get aspect => _aspect;
  List<DrawStroke> get strokes => List.unmodifiable(_strokes);
  bool get isDrawing => _points.isNotEmpty;
  bool get canUndo => _depth > 0 && !isDrawing;
  bool get canRedo => _redo.isNotEmpty && !isDrawing;
  bool get isEmpty => _strokes.isEmpty && !isDrawing;

  DrawingDocument get document => DrawingDocument(
    background: _background,
    strokes: strokes,
    aspect: _aspect,
  );

  /// The unfinished stroke, for live painting (null when not drawing).
  DrawStroke? get current => _points.isEmpty
      ? null
      : DrawStroke(
          brush: brush,
          color: color,
          width: width,
          points: List.of(_points),
          times: List.of(_times),
          seed: _seed,
          shape: brush == BrushType.stamp ? shape : null,
          mirror: mirror,
          pressures: _hasPressure ? List.of(_pressures) : null,
        );

  void setBackground(String id) {
    if (drawingBackgrounds.contains(id)) _background = id;
  }

  /// Takes the shape of the space the canvas has (clamped), but only while
  /// nothing is drawn and nothing can be redone: strokes keep the aspect
  /// they were drawn on. Returns whether the aspect changed.
  bool adoptAspect(double aspect) {
    if (_strokes.isNotEmpty || _redo.isNotEmpty || isDrawing) return false;
    final next = clampDrawingAspect(aspect);
    if (next == _aspect) return false;
    _aspect = next;
    return true;
  }

  /// [p] is in fractions of the canvas width (x 0..1, y 0..1/[aspect]).
  /// [pressure] is only passed for a stylus.
  void start(Offset p, {double? pressure}) {
    if (isDrawing) return;
    _seed = _random.nextInt(1 << 30);
    _hasPressure = pressure != null;
    _points.clear();
    _times.clear();
    _pressures.clear();
    _add(p, pressure);
  }

  void extend(Offset p, {double? pressure}) {
    if (!isDrawing) return;
    // Skip points that barely moved: keeps strokes small and smooth.
    if ((p - _points.last).distance < 0.002) return;
    _add(p, pressure);
  }

  void _add(Offset p, double? pressure) {
    _points.add(Offset(p.dx.clamp(0.0, 1.0), p.dy.clamp(0.0, 1 / _aspect)));
    _times.add(_nowMs());
    if (_hasPressure) _pressures.add((pressure ?? 1).clamp(0.0, 1.0));
  }

  /// Finishes the stroke and returns it (null if nothing was being drawn).
  DrawStroke? end() {
    final s = current;
    _points.clear();
    _times.clear();
    _pressures.clear();
    if (s == null) return null;
    _strokes.add(s);
    _redo.clear();
    _depth = min(_depth + 1, undoLimit);
    return s;
  }

  /// Abandons the stroke in progress (pointer cancelled).
  void cancel() {
    _points.clear();
    _times.clear();
    _pressures.clear();
  }

  void undo() {
    if (!canUndo) return;
    _redo.add(_strokes.removeLast());
    _depth--;
  }

  void redo() {
    if (!canRedo) return;
    _strokes.add(_redo.removeLast());
    _depth = min(_depth + 1, undoLimit);
  }

  /// Removes everything. The screen asks the child to confirm first, so this
  /// is not undoable.
  void clear() {
    _strokes.clear();
    _redo.clear();
    _depth = 0;
    cancel();
  }
}

/// Reflection across the vertical centre line of the canvas. x is a
/// fraction of the width whatever the aspect, so the centre is x = 0.5.
Offset mirrorPoint(Offset p) => Offset(1 - p.dx, p.dy);
