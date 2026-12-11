import 'dart:typed_data';
import 'dart:ui';

import 'package:smart_kids_doodle/core/drawing/brush_renderer.dart';
import 'package:smart_kids_doodle/core/drawing/draw_stroke.dart';

/// Makes the small PNG a drawing is saved with, shown in the gallery, the
/// parent's artwork list and the backup (FR-DRW-01, NFR-05, ADR-064).
///
/// Re-rendering every stroke on each autosave cost about 80 MB of native
/// memory for a busy chalk or crayon drawing, so instead it:
///
/// * scales down the image the drawing pad has already baked, when it is
///   given one that shows exactly the strokes being saved;
/// * otherwise paints the strokes without their texture specks;
/// * and hands back the last PNG when nothing changed since it was made.
///
/// The parent's full-size export still redraws everything from the vector
/// data ([renderDrawingPng]).
class DrawingThumbnailer {
  DrawingThumbnailer({this.size = 256});

  /// Side of the square thumbnail in px; a drawing of another shape is
  /// letterboxed inside it.
  final int size;

  String? _background;
  double? _aspect;
  List<DrawStroke> _strokes = const [];
  Uint8List? _png;
  int _renders = 0;

  /// How many thumbnails were actually drawn rather than reused.
  int get renders => _renders;

  /// The PNG for [document]. [baked], if given, must show exactly
  /// [document]'s background and strokes; the thumbnailer takes ownership
  /// of it and disposes it.
  Future<Uint8List> thumbnail(DrawingDocument document, {Image? baked}) async {
    final last = _png;
    if (last != null && _matches(document)) {
      baked?.dispose();
      return last;
    }
    final background = document.background;
    final aspect = document.aspect;
    final strokes = List<DrawStroke>.of(document.strokes);
    final side = size.toDouble();
    Picture? picture;
    Image? image;
    try {
      final recorder = PictureRecorder();
      final canvas = Canvas(recorder);
      // A drawing that is not square is fitted in the middle, the margin
      // filled from its background (ADR-066).
      paintLetterboxed(canvas, Size(side, side), aspect, background, (inside) {
        if (baked != null) {
          canvas.drawImageRect(
            baked,
            Rect.fromLTWH(
              0,
              0,
              baked.width.toDouble(),
              baked.height.toDouble(),
            ),
            inside,
            Paint()..filterQuality = FilterQuality.medium,
          );
        } else {
          canvas
            ..save()
            ..translate(inside.left, inside.top);
          paintDrawing(
            canvas,
            inside.size,
            background,
            strokes,
            texture: false,
          );
          canvas.restore();
        }
      });
      picture = recorder.endRecording();
      image = await picture.toImage(size, size);
      final data = await image.toByteData(format: ImageByteFormat.png);
      final png = data!.buffer.asUint8List();
      _renders++;
      _background = background;
      _aspect = aspect;
      _strokes = strokes;
      _png = png;
      return png;
    } finally {
      image?.dispose();
      picture?.dispose();
      baked?.dispose();
    }
  }

  /// Same background and the very same stroke objects, in order.
  bool _matches(DrawingDocument document) {
    final strokes = document.strokes;
    if (document.background != _background ||
        document.aspect != _aspect ||
        strokes.length != _strokes.length) {
      return false;
    }
    for (var i = 0; i < strokes.length; i++) {
      if (!identical(strokes[i], _strokes[i])) return false;
    }
    return true;
  }
}
