import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/drag_game/drag_board.dart';
import 'package:smart_kids_doodle/core/drag_game/drag_models.dart';
import 'package:smart_kids_doodle/core/drag_game/drop_resolver.dart';
import 'package:smart_kids_doodle/core/games/game_definition.dart';
import 'package:smart_kids_doodle/features/game_host/game_host_controller.dart';
import 'package:smart_kids_doodle/features/game_host/widgets/shape_paths.dart';

/// Paints a shape-sorter round: holes, pieces, the held piece lifted with a
/// shadow, a wrong-drop shake on the hole and the hint glow.
class DragBoardPainter extends CustomPainter {
  DragBoardPainter({
    required this.board,
    required this.round,
    required this.hintPieceId,
    required this.lastDrop,
    required this.anim,
    required Listenable repaint,
  }) : super(repaint: Listenable.merge([repaint, anim]));

  final DragBoard? Function() board;
  final RoundSpec? Function() round;
  final String? Function() hintPieceId;
  final DropEvent? Function() lastDrop;

  /// 0..1 over the return/shake animation after a drop.
  final Animation<double> anim;

  @override
  void paint(Canvas canvas, Size size) {
    final b = board();
    final r = round();
    if (b == null || r == null) return;
    final hint = hintPieceId();
    final drop = lastDrop();
    final t = Curves.easeOut.transform(anim.value);

    String? hintTarget;
    if (hint != null) {
      for (final p in b.spec.pieces) {
        if (p.id != hint) continue;
        for (final tg in b.spec.targets) {
          if (b.spec.matches(p, tg)) hintTarget = tg.id;
        }
      }
    }

    for (final tg in b.spec.targets) {
      var center = tg.center;
      if (drop != null &&
          drop.kind == DropKind.wrong &&
          drop.targetId == tg.id &&
          anim.value < 1) {
        center += Offset(sin(anim.value * pi * 6) * 10 * (1 - anim.value), 0);
      }
      final rect = Rect.fromCenter(
        center: center,
        width: tg.size,
        height: tg.size,
      );
      final path = shapePath(
        tg.payload as String? ?? '',
        rect,
        rotation: r.targetRotations[tg.id] ?? 0,
      );
      canvas.drawPath(path, Paint()..color = const Color(0xFFCFD8DC));
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = tg.id == hintTarget ? 8 : 3
          ..color = tg.id == hintTarget
              ? const Color(0xFFFFB300)
              : const Color(0xFF90A4AE),
      );
    }

    // Placed first, then resting, then the held piece on top.
    final ordered = [...b.spec.pieces]
      ..sort((a, c) => _rank(b, a).compareTo(_rank(b, c)));
    for (final p in ordered) {
      var center = b.centerOf(p);
      final held = identical(b.held, p);
      if (!held && !b.isPlaced(p) && drop != null && drop.pieceId == p.id) {
        // Float home from where it was released.
        center = Offset.lerp(drop.from, p.home, t)!;
      }
      _paintPiece(canvas, p, center, held: held, glow: p.id == hint);
    }
  }

  static int _rank(DragBoard b, Piece p) => b.isPlaced(p)
      ? 0
      : identical(b.held, p)
      ? 2
      : 1;

  void _paintPiece(
    Canvas canvas,
    Piece p,
    Offset center, {
    required bool held,
    required bool glow,
  }) {
    final size = p.size * (held ? DragBoard.liftScale : 1);
    final rect = Rect.fromCenter(center: center, width: size, height: size);
    final path = shapePath(p.payload as String? ?? '', rect);
    if (held) {
      canvas.drawPath(
        path.shift(const Offset(0, 10)),
        Paint()
          ..color = const Color(0x55000000)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
      );
    }
    if (glow) {
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 14
          ..color = const Color(0xAAFFB300)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      );
    }
    canvas.drawPath(
      path,
      Paint()..color = shapeColors[p.payload] ?? const Color(0xFFE53935),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = const Color(0x66000000),
    );
  }

  @override
  bool shouldRepaint(DragBoardPainter old) => false; // repaint via listenable
}
