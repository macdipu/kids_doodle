import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/tracing/trace_ink.dart';

/// A short wavy line drawn in a trace ink, so a child sees the ink itself
/// instead of a word (FR-TRC-09).
class InkSwatch extends StatelessWidget {
  const InkSwatch({required this.ink, this.size = 48, super.key});

  final BrushType ink;
  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _SwatchPainter(ink));
}

class _SwatchPainter extends CustomPainter {
  _SwatchPainter(this.ink);

  final BrushType ink;

  /// The wave in a 0..1 box, made once.
  static final List<Offset> _wave = [
    for (var i = 0; i <= 24; i++)
      Offset(0.14 + 0.72 * i / 24, 0.5 - 0.22 * math.sin(i / 24 * 2 * math.pi)),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final pts = [for (final p in _wave) p.scale(size.width, size.height)];
    TraceInkRenderer(style: ink).paint(canvas, [pts], size.shortestSide * 0.17);
  }

  @override
  bool shouldRepaint(_SwatchPainter old) => old.ink != ink;
}
