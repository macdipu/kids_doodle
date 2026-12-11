import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/widgets/game_colors.dart';
import 'package:smart_kids_doodle/core/widgets/game_motion.dart';

/// The app's logo, as on the app icon: three chunky crayons fanned over a
/// scribble on warm cream. The splash screen plays it in: the crayons
/// spring up and fan out, the scribble draws itself, then each crayon rocks
/// gently. With reduced motion it shows the finished logo at once.
///
/// `tool/gen_app_icon.dart` draws the launcher icons with the same
/// [paintCrayonLogoBackground] and [paintCrayonLogo], so the two match.
class CrayonLogo extends StatefulWidget {
  const CrayonLogo({this.size = 240, this.onTap, super.key});

  /// Width and height of the rounded tile.
  final double size;
  final VoidCallback? onTap;

  @override
  State<CrayonLogo> createState() => _CrayonLogoState();
}

class _CrayonLogoState extends State<CrayonLogo> with TickerProviderStateMixin {
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );
  late final AnimationController _idle = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2800),
  );
  Timer? _start;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _intro.value = 1;
      _idle.stop();
      return;
    }
    // A short pause first, so the intro is not lost while the first frames
    // are still busy starting the app.
    if (_intro.isDismissed) {
      _start ??= Timer(const Duration(milliseconds: 400), () {
        if (mounted) _intro.forward();
      });
    }
    if (useAmbientMotion(context)) {
      if (!_idle.isAnimating) _idle.repeat();
    } else {
      _idle.stop();
    }
  }

  @override
  void dispose() {
    _start?.cancel();
    _intro.dispose();
    _idle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.size;
    return Semantics(
      image: true,
      label: 'Smart Kids Doodle',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: Container(
          width: s,
          height: s,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(s * 0.225),
            boxShadow: [
              BoxShadow(
                color: GameColors.darken(
                  GameColors.orange,
                  0.2,
                ).withValues(alpha: 0.35),
                blurRadius: s * 0.08,
                offset: Offset(0, s * 0.04),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(s * 0.225),
            child: CustomPaint(
              size: Size.square(s),
              painter: _LogoPainter(intro: _intro, idle: _idle),
            ),
          ),
        ),
      ),
    );
  }
}

class _LogoPainter extends CustomPainter {
  _LogoPainter({required this.intro, required this.idle})
    : super(repaint: Listenable.merge([intro, idle]));

  final Animation<double> intro;
  final Animation<double> idle;

  @override
  void paint(Canvas canvas, Size size) => paintCrayonLogoFrame(
    canvas,
    size,
    intro.value,
    wobble: idle.isAnimating ? idle.value : null,
  );

  @override
  bool shouldRepaint(_LogoPainter old) => false;
}

/// When each crayon springs up, as parts of the intro: blue, green, pink.
/// Each overshoots once and settles (easeOutBack), so none flies off.
const _crayonTimes = [(0.0, 0.42), (0.1, 0.52), (0.2, 0.62)];

/// The whole logo tile on [size] at moment [t] (0–1) of its intro, with the
/// idle [wobble] phase (0–1, null when still): the crayons spring up one
/// by one, then the scribble draws itself.
void paintCrayonLogoFrame(
  Canvas canvas,
  Size size,
  double t, {
  double? wobble,
}) {
  final all = Offset.zero & size;
  paintCrayonLogoBackground(canvas, all, all);
  final side = size.width * crayonLogoShare;
  paintCrayonLogo(
    canvas,
    Rect.fromCenter(center: all.center, width: side, height: side),
    scribble: Curves.easeInOut.transform(const Interval(0.35, 1).transform(t)),
    crayons: [
      for (final (start, end) in _crayonTimes)
        Curves.easeOutBack.transform(Interval(start, end).transform(t)),
    ],
    wobble: wobble,
  );
}

// ---------------------------------------------------------------------------
// Painting in `dart:ui`, shared with tool/gen_app_icon.dart.

const _purple = ui.Color(0xFFA560E8);
const _pink = ui.Color(0xFFFF6FAE);
const _blue = ui.Color(0xFF1CB0F6);
const _green = ui.Color(0xFF58CC02);
const _orange = ui.Color(0xFFFF9600);
const _white = ui.Color(0xFFFFFFFF);
const _black = ui.Color(0xFF000000);

/// How much of the visible square the crayons and scribble fill.
const double crayonLogoShare = 0.86;

/// [c] lighter (positive [t]) or darker (negative [t]), mixed with white or
/// black.
ui.Color shadeColor(ui.Color c, double t) =>
    ui.Color.lerp(c, t >= 0 ? _white : _black, t.abs())!;

/// A paint of [color] blurred by [sigma], for shadows and glows.
ui.Paint blurredPaint(ui.Color color, double sigma) => ui.Paint()
  ..color = color
  ..maskFilter = ui.MaskFilter.blur(ui.BlurStyle.normal, sigma);

/// [p] turned into a round-capped line [width] wide; unchanged when
/// [width] is null.
ui.Paint strokedPaint(ui.Paint p, double? width) => width == null
    ? p
    : (p
        ..style = ui.PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeCap = ui.StrokeCap.round
        ..strokeJoin = ui.StrokeJoin.round);

/// The warm cream glow behind the logo, filling [all]; [view] is the part
/// that is seen.
void paintCrayonLogoBackground(ui.Canvas canvas, ui.Rect all, ui.Rect view) {
  final w = view.width;
  canvas.drawRect(
    all,
    ui.Paint()
      ..shader = ui.Gradient.radial(
        view.topLeft + ui.Offset(w * 0.5, w * 0.45),
        w * 0.8,
        const [
          ui.Color(0xFFFFFBEF),
          ui.Color(0xFFFFEBC4),
          ui.Color(0xFFFFC98A),
        ],
        const [0, 0.5, 1],
      ),
  );
}

/// The crayons and scribble fitted into the square [box]. For the splash
/// animation, [scribble] is how much of the scribble is drawn (0–1),
/// [crayons] how far each crayon (blue, green, pink) has sprung up (0–1,
/// may overshoot), and [wobble] is the idle phase (0–1) at which each crayon
/// rocks on its own; null keeps them still (the launcher icons).
void paintCrayonLogo(
  ui.Canvas canvas,
  ui.Rect box, {
  double scribble = 1,
  List<double> crayons = const [1, 1, 1],
  double? wobble,
}) {
  final b = box.width;
  ui.Offset p(double x, double y) => box.center + ui.Offset(x * b, y * b);

  // A loopy scribble behind the crayons, as if just drawn.
  if (scribble > 0) {
    final full = ui.Path()..moveTo(p(-0.42, 0.06).dx, p(-0.42, 0.06).dy);
    for (var i = 0; i < 5; i++) {
      final x = -0.42 + i * 0.19;
      full.cubicTo(
        p(x + 0.02, -0.34).dx,
        p(x + 0.02, -0.34).dy,
        p(x + 0.22, -0.34).dx,
        p(x + 0.22, -0.34).dy,
        p(x + 0.12, -0.02).dx,
        p(x + 0.12, -0.02).dy,
      );
    }
    final path = scribble >= 1 ? full : _partOf(full, scribble);
    canvas
      ..drawPath(
        path.shift(ui.Offset(b * 0.01, b * 0.025)),
        strokedPaint(
          blurredPaint(const ui.Color(0x33000000), b * 0.012),
          b * 0.07,
        ),
      )
      ..drawPath(
        path,
        strokedPaint(
          ui.Paint()
            ..shader = ui.Gradient.linear(
              p(-0.45, 0),
              p(0.45, 0),
              const [_purple, _pink, _orange],
              const [0, 0.5, 1],
            ),
          b * 0.07,
        ),
      );
  }

  final width = b * 0.17;
  final length = b * 0.5;
  final foot = p(0, 0.44);
  final fan = [(-0.42, _blue), (0.42, _green), (0.0, _pink)];
  for (final (i, (angle, colour)) in fan.indexed) {
    final up = crayons[i];
    if (up <= 0) continue;
    // Rises from below the tile and fans out from upright as it arrives.
    final rock = wobble == null
        ? 0.0
        : 0.09 * math.sin(2 * math.pi * (wobble + i / 3));
    final a = angle * up.clamp(0.0, 1.2) + rock;
    paintCrayon(
      canvas,
      foot + ui.Offset(math.sin(angle) * b * 0.08 * up, (1 - up) * b * 0.9),
      a,
      width,
      length,
      colour,
    );
  }
}

/// The first [share] of [path], for drawing it bit by bit.
ui.Path _partOf(ui.Path path, double share) {
  final metrics = path.computeMetrics().toList();
  final total = metrics.fold<double>(0, (sum, m) => sum + m.length);
  var left = total * share;
  final out = ui.Path();
  for (final m in metrics) {
    if (left <= 0) break;
    out.addPath(m.extractPath(0, math.min(left, m.length)), ui.Offset.zero);
    left -= m.length;
  }
  return out;
}

/// A chunky crayon standing on [base] and pointing along [angle] (0 is
/// straight up, positive turns right): a shaded cylinder with a paper
/// wrapper, a cone tip and a shadow.
void paintCrayon(
  ui.Canvas canvas,
  ui.Offset base,
  double angle,
  double width,
  double length,
  ui.Color colour, {
  bool shadow = true,
}) {
  final half = width / 2;
  final tip = width * 0.95;
  final body = ui.Path()
    ..addRRect(
      ui.RRect.fromLTRBR(
        -half,
        -length,
        half,
        0,
        ui.Radius.circular(width * 0.2),
      ),
    )
    ..moveTo(-half * 0.92, -length)
    ..lineTo(half * 0.92, -length)
    ..lineTo(half * 0.24, -length - tip)
    ..quadraticBezierTo(0, -length - tip * 1.06, -half * 0.24, -length - tip)
    ..close();
  canvas
    ..save()
    ..translate(base.dx, base.dy)
    ..rotate(angle);
  if (shadow) {
    canvas.drawPath(
      body.shift(ui.Offset(width * 0.28, width * 0.22)),
      blurredPaint(const ui.Color(0x4D000000), width * 0.14),
    );
  }
  final across = ui.Gradient.linear(
    ui.Offset(-half, 0),
    ui.Offset(half, 0),
    [shadeColor(colour, 0.35), colour, shadeColor(colour, -0.32)],
    const [0, 0.42, 1],
  );
  canvas.drawPath(body, ui.Paint()..shader = across);
  final wrap = ui.Rect.fromLTRB(-half, -length * 0.74, half, -length * 0.14);
  final edge = ui.Paint()
    ..color = shadeColor(colour, -0.38)
    ..strokeWidth = width * 0.08;
  canvas
    ..drawRect(
      wrap,
      ui.Paint()
        ..shader = ui.Gradient.linear(
          ui.Offset(-half, 0),
          ui.Offset(half, 0),
          [
            shadeColor(colour, 0.62),
            shadeColor(colour, 0.3),
            shadeColor(colour, -0.1),
          ],
          const [0, 0.42, 1],
        ),
    )
    ..drawLine(wrap.topLeft, wrap.topRight, edge)
    ..drawLine(wrap.bottomLeft, wrap.bottomRight, edge);
  // Two wavy stripes on the wrapper.
  for (final f in [0.38, 0.62]) {
    final y = wrap.top + wrap.height * f;
    canvas.drawPath(
      ui.Path()
        ..moveTo(-half, y)
        ..quadraticBezierTo(-half / 2, y - width * 0.12, 0, y)
        ..quadraticBezierTo(half / 2, y + width * 0.12, half, y),
      ui.Paint()
        ..color = shadeColor(colour, -0.2)
        ..style = ui.PaintingStyle.stroke
        ..strokeWidth = width * 0.07,
    );
  }
  canvas
    // Shine down the left side.
    ..drawLine(
      ui.Offset(-half * 0.5, -length - tip * 0.4),
      ui.Offset(-half * 0.5, -length * 0.06),
      ui.Paint()
        ..color = const ui.Color(0x8CFFFFFF)
        ..strokeWidth = width * 0.13
        ..strokeCap = ui.StrokeCap.round,
    )
    ..restore();
}
