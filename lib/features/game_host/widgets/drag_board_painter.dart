import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/drag_game/drag_board.dart';
import 'package:smart_kids_doodle/core/drag_game/drag_models.dart';
import 'package:smart_kids_doodle/core/drag_game/drop_resolver.dart';
import 'package:smart_kids_doodle/core/games/game_definition.dart';
import 'package:smart_kids_doodle/core/shapes/shape_paths.dart';
import 'package:smart_kids_doodle/features/game_host/game_host_controller.dart';

/// Paints a drag-game round: targets (holes, silhouettes or buckets), pieces,
/// the held piece lifted with a shadow, a wrong-drop shake on the target and
/// the hint glow. Items without an [ItemLook] are drawn as shape sorter
/// shapes.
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
      final look = r.looks[tg.id];
      final style = look?.style ?? LookStyle.hole;
      final path = shapePath(
        look?.shape ?? tg.payload as String? ?? '',
        rect,
        rotation: r.targetRotations[tg.id] ?? 0,
      );
      final hinted = tg.id == hintTarget;
      canvas.drawPath(
        path,
        Paint()
          ..color = style == LookStyle.hole
              ? const Color(0xFFCFD8DC)
              : look?.color ?? const Color(0xFF37474F),
      );
      if (hinted || style != LookStyle.silhouette) {
        canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = hinted ? 8 : 3
            ..color = hinted
                ? const Color(0xFFFFB300)
                : style == LookStyle.hole
                ? const Color(0xFF90A4AE)
                : const Color(0x66000000),
        );
      }
    }

    // Placed first, then resting, then the held piece on top.
    final ordered = [...b.spec.pieces]
      ..sort((a, c) => _rank(b, a).compareTo(_rank(b, c)));
    for (final p in ordered) {
      var center = b.centerOf(p);
      var scale = 1.0;
      final held = identical(b.held, p);
      final on = b.placedOn(p);
      if (on != null && r.looks[on.id]?.style == LookStyle.bucket) {
        // A bucket holds several items: show them small, side by side.
        final ids = b.placedIdsOn(on.id);
        final i = ids.indexOf(p.id);
        scale = 0.5;
        center =
            on.center +
            Offset((i - (ids.length - 1) / 2) * p.size * 0.42, -on.size * 0.1);
      } else if (!held && on == null && drop != null && drop.pieceId == p.id) {
        // Float home from where it was released.
        center = Offset.lerp(drop.from, p.home, t)!;
      }
      _paintPiece(
        canvas,
        p,
        r.looks[p.id],
        center,
        scale: scale,
        held: held,
        glow: p.id == hint,
      );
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
    ItemLook? look,
    Offset center, {
    required double scale,
    required bool held,
    required bool glow,
  }) {
    final size = p.size * scale * (held ? DragBoard.liftScale : 1);
    final rect = Rect.fromCenter(center: center, width: size, height: size);
    final shape = look?.shape ?? p.payload as String? ?? '';
    final path = shapePath(shape, rect);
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
      Paint()
        ..color = look?.color ?? shapeColors[shape] ?? const Color(0xFFE53935),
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
