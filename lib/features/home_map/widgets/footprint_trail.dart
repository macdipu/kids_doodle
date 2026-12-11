import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/widgets/bobbing.dart';
import 'package:smart_kids_doodle/core/widgets/card_face.dart';
import 'package:smart_kids_doodle/core/widgets/game_button.dart';
import 'package:smart_kids_doodle/core/widgets/game_colors.dart';
import 'package:smart_kids_doodle/core/widgets/game_motion.dart';
import 'package:smart_kids_doodle/features/home_map/next_activity.dart';
import 'package:smart_kids_doodle/features/item_hub/item_hub_screen.dart';

/// FR-HOME-02: paw prints that walk along the gap under the suggested world
/// tile to a big round paw button on its bottom-right corner. A badge on
/// the button shows the card (A, the cat…); the paws and the badge take the
/// step's colour. A tap opens that step directly.
///
/// It follows the tile through [link] (the tile is wrapped in a
/// `CompositedTransformTarget`), so it scrolls and pops in with it without
/// measuring anything. The prints step in one after another and the button
/// breathes; both stand still when ambient motion is off (reduce motion).
class FootprintTrail extends StatelessWidget {
  const FootprintTrail({
    required this.link,
    required this.next,
    required this.tileSize,
    required this.onGo,
    super.key,
  });

  /// Room around the tile for the prints and the button.
  static const double margin = 48;

  /// The go button: a primary target (≥ 72 dp, rule 4).
  static const double goSize = 80;

  /// How far the button's centre sits inside the tile's corner, so it
  /// reads as part of the tile and barely reaches into the gaps.
  static const double inset = 22;

  final LayerLink link;
  final NextActivity next;
  final Size tileSize;
  final VoidCallback onGo;

  @override
  Widget build(BuildContext context) {
    final w = tileSize.width;
    final h = tileSize.height;
    final go = Offset(margin + w - inset, margin + h - inset);
    final color = stepIcons[next.step]!.$2;
    return CompositedTransformFollower(
      link: link,
      showWhenUnlinked: false,
      offset: const Offset(-margin, -margin),
      child: SizedBox(
        width: w + margin * 2,
        height: h + margin * 2,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: _Prints(
                  key: const Key('footprint_trail'),
                  tile: Rect.fromLTWH(margin, margin, w, h),
                  goCenter: go,
                  color: color,
                ),
              ),
            ),
            Positioned(
              left: go.dx - goSize / 2,
              top: go.dy - goSize / 2,
              child: Bobbing(
                amplitude: 0,
                scale: 0.08,
                period: const Duration(milliseconds: 1200),
                child: SizedBox(
                  width: goSize,
                  height: goSize,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      GameButton(
                        key: const Key('next_go'),
                        circle: true,
                        width: goSize,
                        height: goSize,
                        color: GameColors.white,
                        semanticLabel: 'go',
                        onPressed: onGo,
                        child: CustomPaint(
                          size: const Size.square(goSize * 0.6),
                          painter: _PawPainter(color),
                        ),
                      ),
                      // The card the button starts, on a disc of the step's
                      // colour (A, the cat…).
                      Positioned(
                        right: -10,
                        top: -10,
                        child: IgnorePointer(
                          child: Container(
                            width: 42,
                            height: 42,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 3),
                            ),
                            child: CardFace(next.card, plain: true, size: 26),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One big paw print, the face of the go button.
class _PawPainter extends CustomPainter {
  const _PawPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) => _paintPaw(
    canvas,
    size.center(Offset(0, size.height * 0.08)),
    0,
    size.width * 0.62,
    Paint()..color = color,
  );

  @override
  bool shouldRepaint(_PawPainter old) => old.color != color;
}

/// A paw print centred at [c], toes pointing along [angle] (0 = up), [s]
/// wide (the pad; the toes reach a little higher).
void _paintPaw(Canvas canvas, Offset c, double angle, double s, Paint paint) {
  canvas
    ..save()
    ..translate(c.dx, c.dy)
    ..rotate(angle)
    ..drawOval(
      Rect.fromCenter(center: Offset(0, s * 0.3), width: s, height: s * 0.8),
      paint,
    );
  for (final (x, y) in const [
    (-0.5, -0.25),
    (-0.18, -0.55),
    (0.18, -0.55),
    (0.5, -0.25),
  ]) {
    canvas.drawCircle(Offset(x * s, y * s), s * 0.2, paint);
  }
  canvas.restore();
}

/// The paw prints leading to the go button.
class _Prints extends StatefulWidget {
  const _Prints({
    required this.tile,
    required this.goCenter,
    required this.color,
    super.key,
  });

  final Rect tile;
  final Offset goCenter;
  final Color color;

  @override
  State<_Prints> createState() => _PrintsState();
}

class _PrintsState extends State<_Prints> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (useAmbientMotion(context)) {
      if (!_c.isAnimating) _c.repeat();
    } else {
      _c
        ..stop()
        ..value = 1;
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _TrailPainter(
      tile: widget.tile,
      goCenter: widget.goCenter,
      color: widget.color,
      progress: _c,
      still: !useAmbientMotion(context),
    ),
  );
}

class _TrailPainter extends CustomPainter {
  _TrailPainter({
    required this.tile,
    required this.goCenter,
    required this.color,
    required this.progress,
    required this.still,
  }) : super(repaint: progress);

  /// Distance between two prints; the trail has 3 to 6 of them.
  static const double stride = 26;

  /// Print size: small enough to walk in the 20 dp gap between tile rows.
  static const double print = 13;

  final Rect tile;
  final Offset goCenter;
  final Color color;
  final Animation<double> progress;

  /// Reduce motion: every print shown, none fading.
  final bool still;

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;
    // No glow round the tile: a blur redrawn every frame is costly on
    // low-end phones.
    // The prints walk right along the gap under the tile, from below its
    // left edge to the go button.
    final y = tile.bottom + 11;
    final x0 = tile.left + print;
    final x1 = goCenter.dx - FootprintTrail.goSize / 2 - print * 0.8;
    final count = ((x1 - x0) / stride).floor().clamp(2, 5) + 1;
    for (var i = 0; i < count; i++) {
      final u = i / (count - 1);
      // Each print appears in turn, then the whole trail fades together.
      final appear = still ? 1.0 : ((t * 1.6 - u) * 6).clamp(0.0, 1.0);
      final fade = still ? 1.0 : (1 - (t - 0.85) / 0.15).clamp(0.0, 1.0);
      final alpha = appear * fade;
      if (alpha <= 0) continue;
      // Left and right paws take turns either side of the path.
      final c = Offset(x0 + (x1 - x0) * u, y + (i.isEven ? -3 : 3));
      // A white rim first, so the prints read on the sky and on tiles.
      _paintPaw(
        canvas,
        c,
        math.pi / 2,
        print + 4,
        Paint()..color = Colors.white.withValues(alpha: alpha),
      );
      _paintPaw(
        canvas,
        c,
        math.pi / 2,
        print,
        Paint()..color = color.withValues(alpha: alpha),
      );
    }
  }

  @override
  bool shouldRepaint(_TrailPainter old) =>
      old.tile != tile ||
      old.goCenter != goCenter ||
      old.color != color ||
      old.still != still;
}
