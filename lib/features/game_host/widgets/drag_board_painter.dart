import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/drag_game/drag_board.dart';
import 'package:smart_kids_doodle/core/drag_game/drag_models.dart';
import 'package:smart_kids_doodle/core/drag_game/drop_resolver.dart';
import 'package:smart_kids_doodle/core/games/game_definition.dart';
import 'package:smart_kids_doodle/core/shapes/shape_paths.dart';
import 'package:smart_kids_doodle/core/widgets/card_face.dart';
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
    this.pictureOf = _noPicture,
    this.demoCarry = _noCarry,
  }) : super(repaint: Listenable.merge([repaint, anim]));

  static CardPicture? _noPicture(String cardId) => null;

  static ({String pieceId, Offset at})? _noCarry() => null;

  /// The piece the demo hand is carrying and where its fingertip is
  /// (ADR-070), or null. Drawn lifted, like a held piece.
  final ({String pieceId, Offset at})? Function() demoCarry;

  /// The picture for an [ItemLook.picture] card id (picture sort).
  final CardPicture? Function(String cardId) pictureOf;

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
      final look = r.looks[tg.id];
      final drawn = tg.size * (look?.scale ?? 1);
      final rect = Rect.fromCenter(center: center, width: drawn, height: drawn);
      final style = look?.style ?? LookStyle.hole;
      final path = shapePath(
        look?.shape ?? tg.payload as String? ?? '',
        rect,
        rotation: r.targetRotations[tg.id] ?? 0,
      );
      final hinted = tg.id == hintTarget;
      final tint = look?.color ?? const Color(0xFF37474F);
      canvas.drawPath(
        path,
        Paint()
          ..color = switch (style) {
            LookStyle.hole => const Color(0xFFCFD8DC),
            LookStyle.rim => tint.withValues(alpha: 0.25),
            _ => tint,
          },
      );
      if (hinted || style != LookStyle.silhouette) {
        canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = hinted
                ? 8
                : style == LookStyle.rim
                ? 6
                : 3
            ..color = hinted
                ? const Color(0xFFFFB300)
                : switch (style) {
                    LookStyle.hole => const Color(0xFF90A4AE),
                    LookStyle.rim => tint,
                    _ => const Color(0x66000000),
                  },
        );
      }
      // The count basket's number sits low on the bucket, under the items.
      _paintLabel(
        canvas,
        look?.label,
        center + Offset(0, drawn * 0.12),
        drawn * 0.32,
      );
    }

    for (final d in r.decorations) {
      _paintItem(canvas, d.look.shape, d.look, d.center, d.size * d.look.scale);
    }

    // Placed first, then resting, then the held piece on top.
    final ordered = [...b.spec.pieces]
      ..sort((a, c) => _rank(b, a).compareTo(_rank(b, c)));
    final carry = demoCarry();
    Piece? carried;
    for (final p in ordered) {
      // The demo hand's piece is drawn last, on top.
      if (carry != null &&
          carry.pieceId == p.id &&
          !b.isPlaced(p) &&
          b.held == null) {
        carried = p;
        continue;
      }
      final look = r.looks[p.id];
      var center = b.centerOf(p);
      var size = p.size * (look?.scale ?? 1);
      var rotation = 0.0;
      final held = identical(b.held, p);
      final on = b.placedOn(p);
      // Eaten: a mouth keeps nothing on show.
      if (on != null && r.looks[on.id]?.style == LookStyle.mouth) continue;
      if (on != null && r.looks[on.id]?.style == LookStyle.bucket) {
        // A bucket holds several items: show them small, in rows of 5,
        // sticking out above the rim (they can be the bucket's own colour).
        final ids = b.placedIdsOn(on.id);
        final i = ids.indexOf(p.id);
        final row = i ~/ _perBucketRow;
        final inRow = min(_perBucketRow, ids.length - row * _perBucketRow);
        final col = i % _perBucketRow;
        size *= 0.5;
        center =
            on.center +
            Offset(
              (col - (inRow - 1) / 2) * p.size * 0.42,
              -on.size * 0.36 - row * p.size * 0.34,
            );
      } else if (on != null) {
        // A placed piece takes its slot's size and turn (a car's body, a
        // train car, a turned hole).
        size = on.size * (r.looks[on.id]?.scale ?? 1);
        rotation = r.targetRotations[on.id] ?? 0;
      } else if (!held && drop != null && drop.pieceId == p.id) {
        // Float home from where it was released.
        center = Offset.lerp(drop.from, p.home, t)!;
      }
      if (held) size *= DragBoard.liftScale;
      _paintItem(
        canvas,
        look?.shape ?? p.payload as String? ?? '',
        look,
        center,
        size,
        rotation: rotation,
        held: held,
        glow: p.id == hint,
      );
    }
    if (carried != null && carry != null) {
      // Lifted above the fingertip, as a piece the child holds.
      final look = r.looks[carried.id];
      _paintItem(
        canvas,
        look?.shape ?? carried.payload as String? ?? '',
        look,
        carry.at - const Offset(0, DragBoard.liftOffset),
        carried.size * (look?.scale ?? 1) * DragBoard.liftScale,
        held: true,
      );
    }
  }

  static const _perBucketRow = 5;

  static int _rank(DragBoard b, Piece p) => b.isPlaced(p)
      ? 0
      : identical(b.held, p)
      ? 2
      : 1;

  /// A coloured shape of [size] dp: a piece, or a board decoration.
  void _paintItem(
    Canvas canvas,
    String shape,
    ItemLook? look,
    Offset center,
    double size, {
    double rotation = 0,
    bool held = false,
    bool glow = false,
  }) {
    final rect = Rect.fromCenter(center: center, width: size, height: size);
    final path = shapePath(shape, rect, rotation: rotation);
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
    // A picture piece: the picture on a white disc.
    final picture = switch (look?.picture) {
      final id? => pictureOf(id),
      null => null,
    };
    canvas.drawPath(
      path,
      Paint()
        ..color = picture != null
            ? const Color(0xFFFFFFFF)
            : look?.color ?? shapeColors[shape] ?? const Color(0xFFE53935),
    );
    picture?.paintIn(canvas, rect.deflate(size * 0.16));
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = const Color(0x66000000),
    );
    _paintLabel(canvas, look?.label, center, size * 0.5);
  }

  /// A numeral centred on [center] (number train blocks, count basket).
  static void _paintLabel(
    Canvas canvas,
    String? label,
    Offset center,
    double fontSize,
  ) {
    if (label == null) return;
    final tp = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w800,
          color: const Color(0xFF263238),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
    tp.dispose();
  }

  @override
  bool shouldRepaint(DragBoardPainter old) => false; // repaint via listenable
}
