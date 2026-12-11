import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/games/dot_to_dot.dart';
import 'package:smart_kids_doodle/core/widgets/game_colors.dart';
import 'package:smart_kids_doodle/features/game_host/game_host_controller.dart';

const dotBoardKey = Key('dot_board');

/// Dot-to-dot: numbered dots; touching the next one draws a line to it.
/// The next dot is ringed on the guided level, and after a second miss on
/// the others. A wrong dot flashes red. The finished shape fills with its
/// colour.
class DotBoardView extends StatefulWidget {
  const DotBoardView({required this.controller, super.key});

  final GameHostController controller;

  @override
  State<DotBoardView> createState() => _DotBoardViewState();
}

class _DotBoardViewState extends State<DotBoardView> {
  int? _wrong;

  void _down(PointerDownEvent e) {
    final round = widget.controller.dots;
    if (round == null) return;
    final i = round.dotAt(e.localPosition);
    final result = widget.controller.touchDots(e.localPosition);
    if (result == DotTap.wrong) {
      setState(() => _wrong = i);
      Future<void>.delayed(const Duration(milliseconds: 400), () {
        if (mounted && _wrong == i) setState(() => _wrong = null);
      });
    }
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: widget.controller.repaint,
    builder: (context, _, _) {
      final round = widget.controller.dots;
      if (round == null) return const SizedBox.shrink(key: dotBoardKey);
      final hint = widget.controller.session?.hintPieceId;
      return Listener(
        key: dotBoardKey,
        behavior: HitTestBehavior.opaque,
        onPointerDown: _down,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // The filled shape fades in when the last dot is joined.
            AnimatedOpacity(
              duration: const Duration(milliseconds: 500),
              opacity: round.isComplete ? 1 : 0,
              child: CustomPaint(painter: _FillPainter(round)),
            ),
            CustomPaint(
              painter: _DotPainter(
                round: round,
                joined: round.joined,
                ring: round.guided || hint == 'dot_${round.next}',
                wrong: _wrong,
              ),
            ),
          ],
        ),
      );
    },
  );
}

class _FillPainter extends CustomPainter {
  _FillPainter(this.round);

  final DotToDotRound round;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      Path()..addPolygon(round.dots, true),
      Paint()..color = round.color.withValues(alpha: 0.85),
    );
  }

  @override
  bool shouldRepaint(_FillPainter old) => old.round != round;
}

class _DotPainter extends CustomPainter {
  _DotPainter({
    required this.round,
    required this.joined,
    required this.ring,
    required this.wrong,
  });

  final DotToDotRound round;
  final int joined;
  final bool ring;
  final int? wrong;

  static const dot = 14.0;

  @override
  void paint(Canvas canvas, Size size) {
    final dots = round.dots;
    // The line so far (closed once every dot is joined).
    if (joined > 1) {
      canvas.drawPath(
        Path()..addPolygon(dots.sublist(0, joined), round.isComplete),
        Paint()
          ..color = const Color(0xFF424242)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 8
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }
    for (var i = 0; i < dots.length; i++) {
      final c = dots[i];
      final done = i < joined;
      if (ring && i == joined) {
        canvas.drawCircle(
          c,
          dot + 12,
          Paint()
            ..color = GameColors.gold
            ..style = PaintingStyle.stroke
            ..strokeWidth = 6,
        );
      }
      canvas.drawCircle(
        c,
        dot,
        Paint()
          ..color = i == wrong
              ? GameColors.red
              : done
              ? GameColors.green
              : const Color(0xFF424242),
      );
      // The dot's number, outside the shape (away from its centre).
      final away = c - round.centre;
      final dir = away.distance == 0
          ? const Offset(0, -1)
          : away / away.distance;
      final text = TextPainter(
        text: TextSpan(
          text: '${i + 1}',
          style: const TextStyle(
            color: Color(0xFF212121),
            fontSize: 24,
            fontWeight: FontWeight.w900,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final at = c + dir * (dot + 18);
      text.paint(
        canvas,
        Offset(
          (at.dx - text.width / 2).clamp(0, max(0, size.width - text.width)),
          (at.dy - text.height / 2).clamp(0, max(0, size.height - text.height)),
        ),
      );
    }
  }

  @override
  bool shouldRepaint(_DotPainter old) =>
      old.round != round ||
      old.joined != joined ||
      old.ring != ring ||
      old.wrong != wrong;
}
