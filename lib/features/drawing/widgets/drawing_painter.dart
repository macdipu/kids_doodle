import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/drawing/brush_renderer.dart';
import 'package:smart_kids_doodle/core/drawing/draw_stroke.dart';
import 'package:smart_kids_doodle/features/drawing/drawing_controller.dart';

/// Bakes the finished strokes into one raster image, so a frame draws one
/// image plus the stroke in progress instead of every stroke (the 55 fps
/// budget, FR-DRW-01; "StrokeBaker" in docs/COLORING_DRAWING.md). Adding a
/// stroke paints just that stroke onto the previous image; undo, a new
/// background or a new size rebuilds it.
class StrokeCache {
  ui.Image? _image;
  Size _size = Size.zero;
  double _dpr = 1;
  String _background = '';
  int _count = 0;
  DrawStroke? _last;

  /// The baked image for [strokes] at [size] logical px, or null if baking
  /// is not possible (the caller then paints directly).
  ui.Image? image(
    Size size,
    double dpr,
    String background,
    List<DrawStroke> strokes,
  ) {
    final last = strokes.isEmpty ? null : strokes.last;
    final sameBase =
        _image != null &&
        size == _size &&
        dpr == _dpr &&
        background == _background;
    if (sameBase && strokes.length == _count && identical(last, _last)) {
      return _image;
    }
    final extend =
        sameBase &&
        strokes.length == _count + 1 &&
        (_count == 0 || identical(strokes[_count - 1], _last));
    try {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      if (extend) canvas.drawImage(_image!, Offset.zero, Paint());
      canvas
        ..save()
        ..scale(dpr);
      if (extend) {
        paintStroke(canvas, size, last!);
      } else {
        paintDrawing(canvas, size, background, strokes);
      }
      canvas.restore();
      final picture = recorder.endRecording();
      final next = picture.toImageSync(
        (size.width * dpr).ceil(),
        (size.height * dpr).ceil(),
      );
      picture.dispose();
      _image?.dispose();
      _image = next;
      _size = size;
      _dpr = dpr;
      _background = background;
      _count = strokes.length;
      _last = last;
      return _image;
    } on Object catch (e) {
      debugPrint('Baking strokes failed, painting directly: $e');
      dispose();
      return null;
    }
  }

  /// A new handle to the baked image if it shows exactly [background] and
  /// [strokes] (no rebuild), else null. The caller must dispose it; the
  /// thumbnail is scaled down from it (ADR-064).
  ui.Image? snapshot(String background, List<DrawStroke> strokes) {
    final image = _image;
    if (image == null ||
        background != _background ||
        strokes.length != _count ||
        (strokes.isNotEmpty && !identical(strokes.last, _last))) {
      return null;
    }
    return image.clone();
  }

  void dispose() {
    _image?.dispose();
    _image = null;
    _count = 0;
    _last = null;
  }
}

/// Paints the drawing from the controller: the baked strokes, the stroke in
/// progress on top, or the replay while it runs.
class DrawingPainter extends CustomPainter {
  DrawingPainter({
    required this.controller,
    required this.cache,
    required this.devicePixelRatio,
  }) : super(repaint: controller.repaint);

  final DrawingController controller;
  final StrokeCache cache;
  final double devicePixelRatio;

  @override
  void paint(Canvas canvas, Size size) {
    final session = controller.session;
    final replay = controller.replayStrokes;
    if (replay != null) {
      paintDrawing(canvas, size, session.background, replay);
      return;
    }
    final baked = cache.image(
      size,
      devicePixelRatio,
      session.background,
      session.strokes,
    );
    if (baked == null) {
      paintDrawing(canvas, size, session.background, session.strokes);
    } else {
      canvas
        ..save()
        ..scale(1 / devicePixelRatio)
        ..drawImage(
          baked,
          Offset.zero,
          Paint()..filterQuality = FilterQuality.low,
        )
        ..restore();
    }
    final live = session.current;
    if (live != null) paintStroke(canvas, size, live);
  }

  @override
  bool shouldRepaint(DrawingPainter old) => false; // repaint via listenable
}
