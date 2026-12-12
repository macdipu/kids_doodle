// Draws the Google Play feature graphic (1024 x 500) in code, from the same
// brand pieces as the launcher icon (crayon logo, cream glow, GameColors).
//
//   flutter test tool/gen_store_assets.dart
//
// Writes store/feature_graphic_1024x500.png. It runs under `flutter test`
// because drawing needs `dart:ui`. No people, no photos, no store badges.
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_kids_doodle/core/widgets/crayon_logo.dart';
import 'package:smart_kids_doodle/core/widgets/game_colors.dart';

const _w = 1024.0;
const _h = 500.0;

Future<void> _loadRoboto() async {
  final loader = FontLoader('Roboto');
  for (final f in ['Black', 'Bold']) {
    final bytes = File('assets/fonts/roboto/Roboto-$f.ttf').readAsBytesSync();
    loader.addFont(Future.syncValue(ByteData.sublistView(bytes)));
  }
  await loader.load();
}

void _text(
  ui.Canvas canvas,
  String s,
  ui.Offset topCentre,
  double size,
  FontWeight weight,
  ui.Color colour,
) {
  final tp = TextPainter(
    text: TextSpan(
      text: s,
      style: TextStyle(
        fontFamily: 'Roboto',
        fontSize: size,
        fontWeight: weight,
        color: colour,
        height: 1.05,
      ),
    ),
    textDirection: ui.TextDirection.ltr,
  )..layout();
  tp.paint(canvas, topCentre - ui.Offset(tp.width / 2, 0));
}

/// A rounded tile with a soft shadow, rotated by [tilt] around its centre.
void _tile(
  ui.Canvas canvas,
  ui.Rect r,
  double tilt,
  List<ui.Color> fill,
  void Function(ui.Canvas canvas, ui.Rect r) paint,
) {
  final rr = ui.RRect.fromRectAndRadius(r, const ui.Radius.circular(34));
  canvas
    ..save()
    ..translate(r.center.dx, r.center.dy)
    ..rotate(tilt)
    ..translate(-r.center.dx, -r.center.dy)
    ..drawRRect(
      rr.shift(const ui.Offset(0, 8)),
      ui.Paint()
        ..color = const ui.Color(0x40000000)
        ..maskFilter = const ui.MaskFilter.blur(ui.BlurStyle.normal, 10),
    )
    ..drawRRect(
      rr,
      ui.Paint()..shader = ui.Gradient.linear(r.topLeft, r.bottomRight, fill),
    )
    ..drawRRect(
      rr,
      ui.Paint()
        ..style = ui.PaintingStyle.stroke
        ..strokeWidth = 5
        ..color = const ui.Color(0xFFFFFFFF),
    )
    ..save()
    ..clipRRect(rr);
  paint(canvas, r);
  canvas
    ..restore()
    ..restore();
}

ui.Paint _line(ui.Color c, double w) => ui.Paint()
  ..color = c
  ..style = ui.PaintingStyle.stroke
  ..strokeWidth = w
  ..strokeCap = ui.StrokeCap.round
  ..strokeJoin = ui.StrokeJoin.round;

/// Letter A: dotted guide, the first stroke already traced, a crayon at the
/// pen position.
void _traceA(ui.Canvas canvas, ui.Rect r) {
  ui.Offset p(double x, double y) =>
      r.center + ui.Offset(x * r.width, y * r.height);
  final left = ui.Path()
    ..moveTo(p(-0.25, 0.3).dx, p(-0.25, 0.3).dy)
    ..lineTo(p(0, -0.34).dx, p(0, -0.34).dy);
  final right = ui.Path()
    ..moveTo(p(0, -0.34).dx, p(0, -0.34).dy)
    ..lineTo(p(0.25, 0.3).dx, p(0.25, 0.3).dy);
  final bar = ui.Path()
    ..moveTo(p(-0.15, 0.06).dx, p(-0.15, 0.06).dy)
    ..lineTo(p(0.15, 0.06).dx, p(0.15, 0.06).dy);
  // Wide pale road, then dots.
  for (final path in [left, right, bar]) {
    canvas.drawPath(path, _line(const ui.Color(0x66FFFFFF), 28));
  }
  final dot = ui.Paint()..color = const ui.Color(0xFF8AA0B8);
  for (final path in [right, bar]) {
    for (final m in path.computeMetrics()) {
      for (var d = 0.0; d <= m.length; d += 15) {
        canvas.drawCircle(m.getTangentForOffset(d)!.position, 3.6, dot);
      }
    }
  }
  // Traced stroke: glossy orange.
  canvas
    ..drawPath(
      left.shift(const ui.Offset(0, 4)),
      _line(const ui.Color(0xFFCC4F00), 17),
    )
    ..drawPath(left, _line(GameColors.orange, 17))
    ..drawPath(
      left.shift(const ui.Offset(-3, -3)),
      _line(const ui.Color(0x88FFFFFF), 5),
    );
  // Start dot on the right stroke and a crayon at the apex.
  canvas.drawCircle(p(0, -0.34), 10, ui.Paint()..color = GameColors.green);
  paintCrayon(
    canvas,
    p(0.38, -0.1),
    -2.55,
    r.width * 0.13,
    r.width * 0.28,
    GameColors.pink,
  );
}

/// A red apple with a leaf, half coloured in, on a pale page.
void _apple(ui.Canvas canvas, ui.Rect r) {
  final c = r.center + ui.Offset(0, r.height * 0.05);
  final s = r.width * 0.3;
  final body = ui.Path()
    ..moveTo(c.dx, c.dy - s * 0.7)
    ..cubicTo(
      c.dx + s * 0.7,
      c.dy - s * 1.25,
      c.dx + s * 1.5,
      c.dy - s * 0.1,
      c.dx + s * 0.85,
      c.dy + s * 0.85,
    )
    ..cubicTo(
      c.dx + s * 0.55,
      c.dy + s * 1.3,
      c.dx + s * 0.2,
      c.dy + s * 1.15,
      c.dx,
      c.dy + s * 1.1,
    )
    ..cubicTo(
      c.dx - s * 0.2,
      c.dy + s * 1.15,
      c.dx - s * 0.55,
      c.dy + s * 1.3,
      c.dx - s * 0.85,
      c.dy + s * 0.85,
    )
    ..cubicTo(
      c.dx - s * 1.5,
      c.dy - s * 0.1,
      c.dx - s * 0.7,
      c.dy - s * 1.25,
      c.dx,
      c.dy - s * 0.7,
    )
    ..close();
  final leaf = ui.Path()
    ..moveTo(c.dx + s * 0.05, c.dy - s * 0.75)
    ..quadraticBezierTo(
      c.dx + s * 0.3,
      c.dy - s * 1.55,
      c.dx + s * 0.95,
      c.dy - s * 1.4,
    )
    ..quadraticBezierTo(
      c.dx + s * 0.75,
      c.dy - s * 0.8,
      c.dx + s * 0.05,
      c.dy - s * 0.75,
    )
    ..close();
  canvas
    ..drawPath(
      body,
      ui.Paint()
        ..shader = ui.Gradient.linear(
          c - ui.Offset(s, s),
          c + ui.Offset(s, s),
          [GameColors.lighten(GameColors.red, 0.12), GameColors.red],
        ),
    )
    ..drawPath(leaf, ui.Paint()..color = GameColors.green)
    ..drawPath(
      ui.Path()
        ..moveTo(c.dx, c.dy - s * 0.7)
        ..quadraticBezierTo(
          c.dx - s * 0.05,
          c.dy - s * 1.1,
          c.dx - s * 0.2,
          c.dy - s * 1.3,
        ),
      _line(const ui.Color(0xFF7A4A1E), 7),
    )
    ..drawPath(body, _line(GameColors.darken(GameColors.red, 0.2), 5))
    ..drawOval(
      ui.Rect.fromCenter(
        center: c + ui.Offset(-s * 0.55, -s * 0.2),
        width: s * 0.28,
        height: s * 0.55,
      ),
      ui.Paint()..color = const ui.Color(0x88FFFFFF),
    );
}

void _balloons(ui.Canvas canvas, ui.Rect r) {
  void balloon(double x, double y, double size, ui.Color colour) {
    final c = r.topLeft + ui.Offset(x * r.width, y * r.height);
    final rx = size * 0.5;
    final ry = size * 0.6;
    final string = ui.Path()
      ..moveTo(c.dx, c.dy + ry)
      ..cubicTo(
        c.dx - 12,
        c.dy + ry + 25,
        c.dx + 14,
        c.dy + ry + 45,
        c.dx,
        c.dy + ry + 75,
      );
    canvas
      ..drawPath(string, _line(const ui.Color(0xAAFFFFFF), 3))
      ..drawPath(
        ui.Path()
          ..moveTo(c.dx, c.dy + ry - 2)
          ..lineTo(c.dx - 9, c.dy + ry + 12)
          ..lineTo(c.dx + 9, c.dy + ry + 12)
          ..close(),
        ui.Paint()..color = GameColors.darken(colour, 0.15),
      )
      ..drawOval(
        ui.Rect.fromCenter(center: c, width: rx * 2, height: ry * 2),
        ui.Paint()
          ..shader = ui.Gradient.radial(
            c - ui.Offset(rx * 0.4, ry * 0.4),
            rx * 1.6,
            [GameColors.lighten(colour, 0.2), colour],
          ),
      )
      ..drawOval(
        ui.Rect.fromCenter(
          center: c + ui.Offset(-rx * 0.45, -ry * 0.45),
          width: rx * 0.32,
          height: ry * 0.5,
        ),
        ui.Paint()..color = const ui.Color(0x99FFFFFF),
      );
  }

  balloon(0.3, 0.38, 78, GameColors.pink);
  balloon(0.62, 0.3, 84, GameColors.yellow);
  balloon(0.5, 0.58, 72, GameColors.purple);
  // Sparkle stars.
  final star = ui.Paint()..color = const ui.Color(0xFFFFFFFF);
  for (final (x, y) in [(0.15, 0.15), (0.84, 0.68), (0.2, 0.82)]) {
    canvas.drawCircle(
      r.topLeft + ui.Offset(x * r.width, y * r.height),
      5,
      star,
    );
  }
}

void _scribble(ui.Canvas canvas, ui.Rect r) {
  ui.Offset p(double x, double y) =>
      r.topLeft + ui.Offset(x * r.width, y * r.height);
  final path = ui.Path()..moveTo(p(0.1, 0.62).dx, p(0.1, 0.62).dy);
  for (var i = 0; i < 4; i++) {
    final x = 0.1 + i * 0.2;
    path.cubicTo(
      p(x + 0.02, 0.2).dx,
      p(x + 0.02, 0.2).dy,
      p(x + 0.24, 0.2).dx,
      p(x + 0.24, 0.2).dy,
      p(x + 0.14, 0.58).dx,
      p(x + 0.14, 0.58).dy,
    );
  }
  canvas
    ..drawPath(
      path.shift(const ui.Offset(0, 5)),
      _line(const ui.Color(0x33000000), 15),
    )
    ..drawPath(
      path,
      ui.Paint()
        ..style = ui.PaintingStyle.stroke
        ..strokeWidth = 15
        ..strokeCap = ui.StrokeCap.round
        ..strokeJoin = ui.StrokeJoin.round
        ..shader = ui.Gradient.linear(
          p(0, 0),
          p(1, 0),
          [
            GameColors.purple,
            GameColors.pink,
            GameColors.orange,
            GameColors.yellow,
          ],
          const [0, 0.4, 0.75, 1],
        ),
    );
  paintCrayon(
    canvas,
    p(0.72, 0.98),
    0.55,
    r.width * 0.12,
    r.width * 0.25,
    GameColors.blue,
  );
}

Future<ui.Image> render() {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  const all = ui.Rect.fromLTWH(0, 0, _w, _h);
  paintCrayonLogoBackground(canvas, all, all);

  // Soft confetti dots.
  final rnd = math.Random(7);
  for (var i = 0; i < 26; i++) {
    final c = GameColors.cycle[i % GameColors.cycle.length];
    canvas.drawCircle(
      ui.Offset(rnd.nextDouble() * _w, rnd.nextDouble() * _h),
      4 + rnd.nextDouble() * 7,
      ui.Paint()..color = c.withValues(alpha: 0.28),
    );
  }

  // Left: logo, name, tagline.
  const logo = 270.0;
  paintCrayonLogo(canvas, const ui.Rect.fromLTWH(120, 18, logo, logo));
  _text(
    canvas,
    'Smart Kids',
    const ui.Offset(255, 292),
    60,
    FontWeight.w900,
    GameColors.purple,
  );
  _text(
    canvas,
    'Doodle',
    const ui.Offset(255, 342),
    60,
    FontWeight.w900,
    GameColors.pink,
  );
  _text(
    canvas,
    'Trace  •  Color  •  Draw  •  Play',
    const ui.Offset(255, 432),
    23,
    FontWeight.w700,
    GameColors.ink,
  );

  // Right: 2x2 tiles.
  const t = 208.0;
  const gap = 24.0;
  const x0 = 535.0;
  const y0 = 28.0;
  ui.Rect cell(int col, int row) =>
      ui.Rect.fromLTWH(x0 + col * (t + gap), y0 + row * (t + gap), t, t);
  _tile(canvas, cell(0, 0), -0.04, [
    const ui.Color(0xFFCDEEFF),
    const ui.Color(0xFF8ED8FF),
  ], _traceA);
  _tile(canvas, cell(1, 0), 0.035, [
    const ui.Color(0xFFFFF4C2),
    const ui.Color(0xFFFFE07A),
  ], _apple);
  _tile(canvas, cell(0, 1), 0.03, [
    const ui.Color(0xFF7FD6FF),
    const ui.Color(0xFF1CB0F6),
  ], _balloons);
  _tile(canvas, cell(1, 1), -0.035, [
    const ui.Color(0xFFFFFFFF),
    const ui.Color(0xFFFFE9F3),
  ], _scribble);
  return recorder.endRecording().toImage(_w.toInt(), _h.toInt());
}

void main() {
  test('feature graphic', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await _loadRoboto();
    final image = await render();
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    File('store/feature_graphic_1024x500.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(data!.buffer.asUint8List());
  });
}
