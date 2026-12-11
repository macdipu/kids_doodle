import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/widgets/age_look.dart';
import 'package:smart_kids_doodle/core/widgets/game_motion.dart';

/// Looks a [GameScene] can take.
enum SceneKind {
  /// Blue sky, smiling sun, clouds, green hills (home, menus).
  day,

  /// Warm orange sky for celebrations.
  sunset,

  /// Pink and lilac sky for collections (sticker book, gallery); no sun, so
  /// a full grid stays easy to read.
  candy,

  /// Dark sky with a moon and stars (time to rest).
  night,
}

/// A painted game world behind a child screen: a sky gradient, a sun or
/// moon, drifting clouds and rolling hills. Drawn in code, so it needs no
/// art assets and scales to any screen. [child] is laid on top.
class GameScene extends StatefulWidget {
  const GameScene({
    required this.child,
    this.kind = SceneKind.day,
    this.animated = true,
    this.sun = true,
    this.scaleForAge = true,
    super.key,
  });

  final Widget child;
  final SceneKind kind;

  /// False behind drawing and tracing canvases: the scene is painted once,
  /// without the sun, and never repaints, so the canvas keeps its frame
  /// budget.
  final bool animated;

  /// Whether the day sky shows its sun (off where content scrolls over it).
  final bool sun;

  /// Whether the child is drawn bigger for young children (ADR-029). Off
  /// behind the drawing and coloring canvases, whose pictures are drawn at
  /// screen resolution.
  final bool scaleForAge;

  @override
  State<GameScene> createState() => _GameSceneState();
}

class _GameSceneState extends State<GameScene>
    with SingleTickerProviderStateMixin {
  late final AnimationController _clouds = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 90),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.animated && useAmbientMotion(context)) {
      if (!_clouds.isAnimating) _clouds.repeat();
    } else {
      _clouds.stop();
    }
  }

  @override
  void dispose() {
    _clouds.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(
          child: CustomPaint(
            painter: _ScenePainter(
              widget.kind,
              _clouds,
              sun: widget.animated && widget.sun,
            ),
          ),
        ),
        if (widget.scaleForAge)
          AgeScaled(scale: AgeLook.scaleOf(context), child: widget.child)
        else
          widget.child,
      ],
    );
  }
}

class _Palette {
  const _Palette({
    required this.skyTop,
    required this.skyBottom,
    required this.hillBack,
    required this.hillFront,
    required this.cloud,
  });

  final Color skyTop;
  final Color skyBottom;
  final Color hillBack;
  final Color hillFront;
  final Color cloud;
}

const Map<SceneKind, _Palette> _palettes = {
  SceneKind.day: _Palette(
    skyTop: Color(0xFF4FC3F7),
    skyBottom: Color(0xFFE1F5FE),
    hillBack: Color(0xFF9CCC65),
    hillFront: Color(0xFF66BB6A),
    cloud: Color(0xFFFFFFFF),
  ),
  SceneKind.sunset: _Palette(
    skyTop: Color(0xFFFF8A65),
    skyBottom: Color(0xFFFFE0B2),
    hillBack: Color(0xFFFFB74D),
    hillFront: Color(0xFFFF9800),
    cloud: Color(0xFFFFF3E0),
  ),
  SceneKind.candy: _Palette(
    skyTop: Color(0xFFCE93D8),
    skyBottom: Color(0xFFFCE4EC),
    hillBack: Color(0xFFF8BBD0),
    hillFront: Color(0xFFF48FB1),
    cloud: Color(0xFFFFFFFF),
  ),
  SceneKind.night: _Palette(
    skyTop: Color(0xFF1A237E),
    skyBottom: Color(0xFF3949AB),
    hillBack: Color(0xFF283593),
    hillFront: Color(0xFF1A237E),
    cloud: Color(0x33FFFFFF),
  ),
};

class _ScenePainter extends CustomPainter {
  _ScenePainter(this.kind, this.t, {required this.sun}) : super(repaint: t);

  final SceneKind kind;

  /// Off behind activity canvases, where the sun would peek out between
  /// tool bars and the board.
  final bool sun;
  final Animation<double> t;

  @override
  void paint(Canvas canvas, Size size) {
    final p = _palettes[kind]!;
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [p.skyTop, p.skyBottom],
        ).createShader(rect),
    );

    final unit = math.min(size.width, size.height);
    if (kind == SceneKind.night) {
      _stars(canvas, size, unit);
      _moon(canvas, Offset(size.width * 0.84, unit * 0.18), unit * 0.08);
    } else if (kind == SceneKind.sunset) {
      _sunburst(canvas, Offset(size.width / 2, size.height * 0.45), size);
    } else if (kind == SceneKind.day && sun) {
      // Kept clear of the top-right corner, where the star counter sits.
      final portrait = size.height > size.width;
      _sun(
        canvas,
        portrait
            ? Offset(size.width * 0.5, unit * 0.4)
            : Offset(size.width * 0.7, unit * 0.2),
        unit * 0.085,
      );
    }
    _clouds(canvas, size, unit, p.cloud);
    _hills(canvas, size, p);
  }

  void _sun(Canvas canvas, Offset c, double r) {
    final rays = Paint()
      ..color = const Color(0xFFFFE082)
      ..strokeWidth = r * 0.22
      ..strokeCap = StrokeCap.round;
    final spin = t.value * 2 * math.pi * 3;
    for (var i = 0; i < 10; i++) {
      final a = spin + i * math.pi / 5;
      final d = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(c + d * r * 1.3, c + d * r * 1.75, rays);
    }
    canvas
      ..drawCircle(c, r, Paint()..color = const Color(0xFFFFD54F))
      ..drawCircle(
        c,
        r,
        Paint()
          ..color = const Color(0xFFFFB300)
          ..style = PaintingStyle.stroke
          ..strokeWidth = r * 0.1,
      );
    // A friendly face.
    final eye = Paint()..color = const Color(0xFF5D4037);
    canvas
      ..drawCircle(c + Offset(-r * 0.35, -r * 0.15), r * 0.11, eye)
      ..drawCircle(c + Offset(r * 0.35, -r * 0.15), r * 0.11, eye)
      ..drawArc(
        Rect.fromCircle(center: c + Offset(0, r * 0.05), radius: r * 0.45),
        0.35,
        math.pi - 0.7,
        false,
        Paint()
          ..color = const Color(0xFF5D4037)
          ..style = PaintingStyle.stroke
          ..strokeWidth = r * 0.1
          ..strokeCap = StrokeCap.round,
      );
    final cheek = Paint()..color = const Color(0x66FF7043);
    canvas
      ..drawCircle(c + Offset(-r * 0.6, r * 0.2), r * 0.13, cheek)
      ..drawCircle(c + Offset(r * 0.6, r * 0.2), r * 0.13, cheek);
  }

  void _moon(Canvas canvas, Offset c, double r) {
    canvas
      ..saveLayer(Rect.fromCircle(center: c, radius: r * 1.2), Paint())
      ..drawCircle(c, r, Paint()..color = const Color(0xFFFFF59D))
      ..drawCircle(
        c + Offset(r * 0.45, -r * 0.2),
        r * 0.85,
        Paint()..blendMode = BlendMode.clear,
      )
      ..restore();
  }

  void _stars(Canvas canvas, Size size, double unit) {
    final rng = math.Random(7);
    final paint = Paint()..color = const Color(0xCCFFFFFF);
    for (var i = 0; i < 40; i++) {
      final o = Offset(
        rng.nextDouble() * size.width,
        rng.nextDouble() * size.height * 0.6,
      );
      final twinkle = 0.6 + 0.4 * math.sin(t.value * 40 + i);
      canvas.drawCircle(
        o,
        unit * 0.004 * (1 + rng.nextDouble()) * twinkle,
        paint,
      );
    }
  }

  void _sunburst(Canvas canvas, Offset c, Size size) {
    final r = size.longestSide;
    final paint = Paint()..color = const Color(0x33FFFFFF);
    final spin = t.value * 2 * math.pi * 2;
    const n = 14;
    for (var i = 0; i < n; i++) {
      final a = spin + i * 2 * math.pi / n;
      final path = Path()
        ..moveTo(c.dx, c.dy)
        ..lineTo(c.dx + math.cos(a) * r, c.dy + math.sin(a) * r)
        ..lineTo(
          c.dx + math.cos(a + math.pi / n) * r,
          c.dy + math.sin(a + math.pi / n) * r,
        )
        ..close();
      canvas.drawPath(path, paint);
    }
  }

  void _clouds(Canvas canvas, Size size, double unit, Color color) {
    final paint = Paint()..color = color.withValues(alpha: color.a * 0.9);
    const clouds = [
      // (start x fraction, y fraction of shorter side, scale, speed)
      (0.10, 0.12, 1.0, 1.0),
      (0.55, 0.26, 0.7, 1.6),
      (0.80, 0.42, 0.55, 2.2),
    ];
    for (final (x0, y, s, speed) in clouds) {
      final w = unit * 0.32 * s;
      final span = size.width + w * 2;
      final x = ((x0 * span + t.value * span * speed) % span) - w;
      _cloud(canvas, Offset(x, unit * y), w, paint);
    }
  }

  void _cloud(Canvas canvas, Offset o, double w, Paint paint) {
    final h = w * 0.32;
    canvas
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(o.dx, o.dy, w, h),
          Radius.circular(h / 2),
        ),
        paint,
      )
      ..drawCircle(Offset(o.dx + w * 0.32, o.dy), h * 0.75, paint)
      ..drawCircle(Offset(o.dx + w * 0.62, o.dy + h * 0.05), h * 0.6, paint);
  }

  void _hills(Canvas canvas, Size size, _Palette p) {
    final w = size.width;
    final h = size.height;
    final back = Path()
      ..moveTo(0, h * 0.80)
      ..quadraticBezierTo(w * 0.22, h * 0.68, w * 0.45, h * 0.79)
      ..quadraticBezierTo(w * 0.72, h * 0.90, w, h * 0.72)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    final front = Path()
      ..moveTo(0, h * 0.90)
      ..quadraticBezierTo(w * 0.30, h * 0.80, w * 0.60, h * 0.90)
      ..quadraticBezierTo(w * 0.82, h * 0.96, w, h * 0.86)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas
      ..drawPath(back, Paint()..color = p.hillBack)
      ..drawPath(front, Paint()..color = p.hillFront);
    if (kind == SceneKind.night) return;
    // A few flowers on the front hill.
    final rng = math.Random(3);
    const petals = [Color(0xFFFFFFFF), Color(0xFFFFEB3B), Color(0xFFFF80AB)];
    final r = math.min(w, h) * 0.008;
    for (var i = 0; i < 14; i++) {
      final x = rng.nextDouble() * w;
      final y = h * (0.93 + rng.nextDouble() * 0.06);
      canvas
        ..drawCircle(Offset(x, y), r * 1.6, Paint()..color = petals[i % 3])
        ..drawCircle(
          Offset(x, y),
          r * 0.7,
          Paint()..color = const Color(0xFFFFA000),
        );
    }
  }

  @override
  bool shouldRepaint(_ScenePainter old) => old.kind != kind || old.sun != sun;
}
