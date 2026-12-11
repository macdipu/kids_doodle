import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/tracing/word_animator.dart';

/// Draws the strokes a hand has written so far on the letter being written
/// (a word's letters take turns on the board), plus the hand itself.
class WatchPainter extends CustomPainter {
  WatchPainter({required this.animator, required this.progress})
    : super(repaint: progress);

  final WordAnimator animator;

  /// 0..1 of the animation's total duration.
  final Animation<double> progress;

  @override
  void paint(Canvas canvas, Size size) {
    final word = animator.frameAt(progress.value * animator.totalSeconds);
    final frame = word.frame;
    final strokes = animator.letters[word.letter].strokes;
    final ink = Paint()
      ..color = const Color(0xFF43A047)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = size.height * 0.04;
    for (var i = 0; i < strokes.length; i++) {
      final g = strokes[i];
      if (g.isDot) {
        if (frame.done[i]) {
          canvas.drawCircle(
            g.start,
            ink.strokeWidth / 2,
            Paint()..color = ink.color,
          );
        }
        continue;
      }
      final pts = g.pointsUpTo(frame.drawn[i]);
      if (pts.length < 2) continue;
      final path = Path()..moveTo(pts.first.dx, pts.first.dy);
      for (final p in pts.skip(1)) {
        path.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(path, ink);
    }
    final hand = frame.hand;
    if (hand != null) {
      canvas
        ..drawCircle(hand, 26, Paint()..color = const Color(0xFFFF8F00))
        ..drawCircle(
          hand,
          26,
          Paint()
            ..color = Colors.white
            ..style = PaintingStyle.stroke
            ..strokeWidth = 5,
        );
    }
  }

  @override
  bool shouldRepaint(WatchPainter old) => old.animator != animator;
}
