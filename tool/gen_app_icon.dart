// Draws the app icon in code and writes every launcher size: Android
// (legacy and adaptive layers), iOS and web. Nothing is traced from other
// art, so the icon is original and redrawn at each size, never scaled down.
//
//   flutter test tool/gen_app_icon.dart --plain-name concepts   # preview
//   flutter test tool/gen_app_icon.dart --plain-name generate   # write
//
// It runs under `flutter test` because drawing needs `dart:ui`. Previews
// go to build/app_icon_concepts.png and build/app_icon_preview.png.
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';

// Colours from GameColors, so the icon matches the app.
const _purple = ui.Color(0xFFA560E8);
const _pink = ui.Color(0xFFFF6FAE);
const _blue = ui.Color(0xFF1CB0F6);
const _green = ui.Color(0xFF58CC02);
const _orange = ui.Color(0xFFFF9600);
const _yellow = ui.Color(0xFFFFC800);
const _white = ui.Color(0xFFFFFFFF);
const _black = ui.Color(0xFF000000);

/// The icon designs to choose from.
enum IconConcept {
  /// A glossy balloon letter A with a crayon, on sky blue.
  letter,

  /// Three chunky crayons fanned over a scribble, on warm cream.
  crayons,

  /// A glossy star inside a dotted tracing path, with a crayon, on purple.
  star,
}

/// The design the `generate` test writes.
const IconConcept chosen = IconConcept.crayons;

/// [c] lighter (positive [t]) or darker (negative [t]), mixed with white or
/// black.
ui.Color _shade(ui.Color c, double t) =>
    ui.Color.lerp(c, t >= 0 ? _white : _black, t.abs())!;

ui.Paint _blurred(ui.Color color, double sigma) => ui.Paint()
  ..color = color
  ..maskFilter = ui.MaskFilter.blur(ui.BlurStyle.normal, sigma);

ui.Paint _stroked(ui.Paint p, double? width) => width == null
    ? p
    : (p
        ..style = ui.PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeCap = ui.StrokeCap.round
        ..strokeJoin = ui.StrokeJoin.round);

/// A shape made solid: a soft cast shadow, a side extruded [depth] down in
/// [side], the front lit by [front], and a glossy shine. With [stroke] the
/// path is drawn as a line that wide (a balloon letter); otherwise filled.
void _solid(
  ui.Canvas canvas,
  ui.Path path, {
  required ui.Rect bounds,
  required double depth,
  required ui.Color side,
  required List<ui.Color> front,
  double? stroke,
}) {
  final shadow = _stroked(_blurred(const ui.Color(0x55000000), depth), stroke);
  canvas.drawPath(path.shift(ui.Offset(depth * 0.5, depth * 1.9)), shadow);
  const steps = 14;
  for (var i = steps; i > 0; i--) {
    final t = depth * i / steps;
    canvas.drawPath(
      path.shift(ui.Offset(0, t)),
      _stroked(ui.Paint()..color = _shade(side, -0.18 * i / steps), stroke),
    );
  }
  canvas.drawPath(
    path,
    _stroked(
      ui.Paint()
        ..shader = ui.Gradient.linear(
          bounds.topLeft,
          bounds.bottomRight,
          front,
          [for (var i = 0; i < front.length; i++) i / (front.length - 1)],
        ),
      stroke,
    ),
  );
  final shine = stroke == null ? bounds.shortestSide * 0.06 : stroke * 0.26;
  final off = ui.Offset(-shine * 0.55, -shine * 0.7);
  canvas
    ..save()
    ..clipPath(stroke == null ? path : _outline(path, stroke))
    ..drawPath(
      path.shift(off * (stroke == null ? 0.6 : 1.4)),
      _stroked(_blurred(const ui.Color(0x80FFFFFF), shine * 0.25), shine),
    )
    ..restore();
  if (stroke == null) {
    // A filled shape gets its shine as an inner rim along the top edge.
    canvas
      ..save()
      ..clipPath(path)
      ..drawPath(
        path.shift(ui.Offset(0, shine * 1.2)),
        _stroked(
          _blurred(const ui.Color(0x99FFFFFF), shine * 0.3),
          shine * 1.4,
        ),
      )
      ..restore();
  }
}

/// A fat outline of [path] as a fill region, for clipping: sampled circles
/// along the path, [width] across.
ui.Path _outline(ui.Path path, double width) {
  final out = ui.Path();
  for (final m in path.computeMetrics()) {
    for (var d = 0.0; d <= m.length; d += width * 0.12) {
      final p = m.getTangentForOffset(d)!.position;
      out.addOval(ui.Rect.fromCircle(center: p, radius: width / 2));
    }
  }
  return out;
}

/// A four-pointed twinkle with a glow.
void _sparkle(ui.Canvas canvas, ui.Offset c, double r) {
  final star = ui.Path()..moveTo(c.dx, c.dy - r);
  for (var i = 1; i <= 4; i++) {
    final a = -math.pi / 2 + i * math.pi / 2;
    star.quadraticBezierTo(
      c.dx,
      c.dy,
      c.dx + math.cos(a) * r,
      c.dy + math.sin(a) * r,
    );
  }
  canvas
    ..drawCircle(c, r * 0.6, _blurred(const ui.Color(0x88FFFFFF), r * 0.4))
    ..drawPath(star, ui.Paint()..color = _white);
}

/// A chunky crayon standing on [base] and pointing along [angle] (0 is
/// straight up, positive turns right): a shaded cylinder with a paper
/// wrapper, a cone tip and a shadow.
void _crayon(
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
      _blurred(const ui.Color(0x4D000000), width * 0.14),
    );
  }
  final across = ui.Gradient.linear(
    ui.Offset(-half, 0),
    ui.Offset(half, 0),
    [_shade(colour, 0.35), colour, _shade(colour, -0.32)],
    const [0, 0.42, 1],
  );
  canvas.drawPath(body, ui.Paint()..shader = across);
  final wrap = ui.Rect.fromLTRB(-half, -length * 0.74, half, -length * 0.14);
  final edge = ui.Paint()
    ..color = _shade(colour, -0.38)
    ..strokeWidth = width * 0.08;
  canvas
    ..drawRect(
      wrap,
      ui.Paint()
        ..shader = ui.Gradient.linear(
          ui.Offset(-half, 0),
          ui.Offset(half, 0),
          [_shade(colour, 0.62), _shade(colour, 0.3), _shade(colour, -0.1)],
          const [0, 0.42, 1],
        ),
    )
    // Two wavy stripes on the wrapper.
    ..drawLine(wrap.topLeft, wrap.topRight, edge)
    ..drawLine(wrap.bottomLeft, wrap.bottomRight, edge);
  for (final f in [0.38, 0.62]) {
    final y = wrap.top + wrap.height * f;
    canvas.drawPath(
      ui.Path()
        ..moveTo(-half, y)
        ..quadraticBezierTo(-half / 2, y - width * 0.12, 0, y)
        ..quadraticBezierTo(half / 2, y + width * 0.12, half, y),
      ui.Paint()
        ..color = _shade(colour, -0.2)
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

/// The tip of a crayon drawn by [_crayon].
ui.Offset _tipOf(ui.Offset base, double angle, double width, double length) =>
    base +
    ui.Offset(math.sin(angle), -math.cos(angle)) * (length + width * 0.98);

/// A glow filling [all], brightest at [hub], with faint rays.
void _glow(
  ui.Canvas canvas,
  ui.Rect all,
  ui.Offset hub,
  double radius,
  List<ui.Color> colours, {
  int rays = 14,
}) {
  canvas.drawRect(
    all,
    ui.Paint()
      ..shader = ui.Gradient.radial(hub, radius, colours, const [0, 0.5, 1]),
  );
  if (rays == 0) return;
  final path = ui.Path();
  for (var i = 0; i < rays; i++) {
    final a0 = i * 2 * math.pi / rays;
    final a1 = a0 + math.pi / rays;
    path
      ..moveTo(hub.dx, hub.dy)
      ..lineTo(
        hub.dx + math.cos(a0) * radius * 3,
        hub.dy + math.sin(a0) * radius * 3,
      )
      ..lineTo(
        hub.dx + math.cos(a1) * radius * 3,
        hub.dy + math.sin(a1) * radius * 3,
      )
      ..close();
  }
  canvas.drawPath(path, ui.Paint()..color = const ui.Color(0x14FFFFFF));
}

// ---------------------------------------------------------------------------
// Concepts. Each has a background, drawn over the whole canvas with its
// parts placed in [view], and a foreground fitted into the square [box].

void _letterSky(ui.Canvas canvas, ui.Rect all, ui.Rect view) {
  final w = view.width;
  _glow(
    canvas,
    all,
    view.topLeft + ui.Offset(w * 0.5, w * 0.4),
    w * 0.8,
    const [ui.Color(0xFF9BE6FF), ui.Color(0xFF38BDF8), ui.Color(0xFF0B7BD3)],
  );
  _sparkle(canvas, view.topLeft + ui.Offset(w * 0.17, w * 0.2), w * 0.05);
  _sparkle(canvas, view.topLeft + ui.Offset(w * 0.85, w * 0.24), w * 0.035);
  _sparkle(canvas, view.topLeft + ui.Offset(w * 0.12, w * 0.74), w * 0.028);
}

void _letterFront(ui.Canvas canvas, ui.Rect box) {
  final b = box.width;
  ui.Offset p(double x, double y) => box.center + ui.Offset(x * b, y * b);
  final stroke = b * 0.2;
  final a = ui.Path()
    ..moveTo(p(-0.27, 0.33).dx, p(-0.27, 0.33).dy)
    ..lineTo(p(-0.03, -0.33).dx, p(-0.03, -0.33).dy)
    ..lineTo(p(0.21, 0.33).dx, p(0.21, 0.33).dy)
    ..moveTo(p(-0.15, 0.08).dx, p(-0.15, 0.08).dy)
    ..lineTo(p(0.09, 0.08).dx, p(0.09, 0.08).dy);
  _solid(
    canvas,
    a,
    bounds: ui.Rect.fromPoints(p(-0.37, -0.43), p(0.31, 0.43)),
    depth: b * 0.05,
    side: const ui.Color(0xFFCC4F00),
    front: const [ui.Color(0xFFFFF07A), _yellow, _orange],
    stroke: stroke,
  );
  // A crayon coming down from the top right, its tip on the A's right
  // foot, as if writing it.
  const angle = -2.54;
  final width = b * 0.13;
  final length = b * 0.3;
  final tip = p(0.27, 0.3);
  final base =
      tip -
      ui.Offset(math.sin(angle), -math.cos(angle)) * (length + width * 0.98);
  _crayon(canvas, base, angle, width, length, _pink);
  assert(
    (_tipOf(base, angle, width, length) - tip).distance < 1,
    'the crayon tip should touch the letter',
  );
}

void _crayonsSky(ui.Canvas canvas, ui.Rect all, ui.Rect view) {
  final w = view.width;
  _glow(
    canvas,
    all,
    view.topLeft + ui.Offset(w * 0.5, w * 0.45),
    w * 0.8,
    const [ui.Color(0xFFFFFBEF), ui.Color(0xFFFFEBC4), ui.Color(0xFFFFC98A)],
    rays: 0,
  );
}

void _crayonsFront(ui.Canvas canvas, ui.Rect box) {
  final b = box.width;
  ui.Offset p(double x, double y) => box.center + ui.Offset(x * b, y * b);
  // A loopy scribble behind the crayons, as if just drawn.
  final scribble = ui.Path()..moveTo(p(-0.42, 0.06).dx, p(-0.42, 0.06).dy);
  for (var i = 0; i < 5; i++) {
    final x = -0.42 + i * 0.19;
    scribble.cubicTo(
      p(x + 0.02, -0.34).dx,
      p(x + 0.02, -0.34).dy,
      p(x + 0.22, -0.34).dx,
      p(x + 0.22, -0.34).dy,
      p(x + 0.12, -0.02).dx,
      p(x + 0.12, -0.02).dy,
    );
  }
  canvas
    ..drawPath(
      scribble.shift(ui.Offset(b * 0.01, b * 0.025)),
      _stroked(_blurred(const ui.Color(0x33000000), b * 0.012), b * 0.07),
    )
    ..drawPath(
      scribble,
      _stroked(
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
  final width = b * 0.17;
  final length = b * 0.5;
  final foot = p(0, 0.44);
  for (final (angle, colour) in [
    (-0.42, _blue),
    (0.42, _green),
    (0.0, _pink),
  ]) {
    _crayon(
      canvas,
      foot + ui.Offset(math.sin(angle) * b * 0.08, 0),
      angle,
      width,
      length,
      colour,
    );
  }
}

void _starSky(ui.Canvas canvas, ui.Rect all, ui.Rect view) {
  final w = view.width;
  _glow(
    canvas,
    all,
    view.topLeft + ui.Offset(w * 0.5, w * 0.42),
    w * 0.8,
    const [ui.Color(0xFFD9B8FF), ui.Color(0xFFA560E8), ui.Color(0xFF5B23A8)],
  );
  _sparkle(canvas, view.topLeft + ui.Offset(w * 0.16, w * 0.18), w * 0.04);
  _sparkle(canvas, view.topLeft + ui.Offset(w * 0.86, w * 0.8), w * 0.03);
}

ui.Path _starPath(ui.Offset c, double outer, double inner) {
  final path = ui.Path();
  for (var i = 0; i < 10; i++) {
    final r = i.isEven ? outer : inner;
    final a = -math.pi / 2 + i * math.pi / 5;
    final pt = c + ui.Offset(math.cos(a), math.sin(a)) * r;
    i == 0 ? path.moveTo(pt.dx, pt.dy) : path.lineTo(pt.dx, pt.dy);
  }
  return path..close();
}

void _starFront(ui.Canvas canvas, ui.Rect box) {
  final b = box.width;
  final c = box.center + ui.Offset(-b * 0.04, -b * 0.02);
  // Dotted tracing guide around the star.
  final guide = _starPath(c, b * 0.47, b * 0.22);
  final dot = ui.Paint()..color = const ui.Color(0xCCFFFFFF);
  for (final m in guide.computeMetrics()) {
    for (var d = 0.0; d < m.length; d += b * 0.055) {
      canvas.drawCircle(m.getTangentForOffset(d)!.position, b * 0.014, dot);
    }
  }
  final star = _starPath(c, b * 0.36, b * 0.17);
  // Round the points a little by stroking with a round join.
  _solid(
    canvas,
    star,
    bounds: ui.Rect.fromCircle(center: c, radius: b * 0.38),
    depth: b * 0.05,
    side: const ui.Color(0xFFCC6A00),
    front: const [ui.Color(0xFFFFF27D), _yellow, _orange],
  );
  const angle = -2.54;
  final width = b * 0.13;
  final length = b * 0.28;
  // Tip on the guide's lower-right point, the crayon coming from above.
  final tip =
      c +
      ui.Offset(math.cos(0.3 * math.pi), math.sin(0.3 * math.pi)) * (b * 0.47);
  final base =
      tip -
      ui.Offset(math.sin(angle), -math.cos(angle)) * (length + width * 0.98);
  _crayon(canvas, base, angle, width, length, _blue);
}

typedef _Layer = void Function(ui.Canvas canvas, ui.Rect all, ui.Rect view);
typedef _Front = void Function(ui.Canvas canvas, ui.Rect box);

(_Layer, _Front, double) _parts(IconConcept concept) => switch (concept) {
  IconConcept.letter => (_letterSky, _letterFront, 0.86),
  IconConcept.crayons => (_crayonsSky, _crayonsFront, 0.86),
  IconConcept.star => (_starSky, _starFront, 0.84),
};

/// The whole icon on [size]. [viewShare] is the part of the canvas that is
/// seen (adaptive layers show only the middle); [frontShare] scales the
/// foreground inside it. [round] clips to a rounded square.
ui.Picture drawIcon(
  ui.Size size, {
  IconConcept concept = chosen,
  bool sky = true,
  bool front = true,
  double viewShare = 1,
  double frontShare = 1,
  bool round = false,
}) {
  final (paintSky, paintFront, share) = _parts(concept);
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  final all = ui.Offset.zero & size;
  if (round) {
    canvas.clipRRect(
      ui.RRect.fromRectAndRadius(all, ui.Radius.circular(size.width * 0.225)),
    );
  }
  final view = ui.Rect.fromCenter(
    center: all.center,
    width: size.width * viewShare,
    height: size.height * viewShare,
  );
  if (sky) paintSky(canvas, all, view);
  if (front) {
    final side = view.width * share * frontShare;
    paintFront(
      canvas,
      ui.Rect.fromCenter(center: view.center, width: side, height: side),
    );
  }
  return recorder.endRecording();
}

// ---------------------------------------------------------------------------
// PNG output.

/// A PNG of [image]; with [opaque], RGB only, since the App Store refuses
/// an icon with an alpha channel.
Future<Uint8List> _png(ui.Image image, {bool opaque = false}) async {
  if (!opaque) {
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return data!.buffer.asUint8List();
  }
  final rgba = (await image.toByteData())!.buffer.asUint8List();
  final w = image.width;
  final h = image.height;
  final raw = BytesBuilder();
  for (var y = 0; y < h; y++) {
    raw.addByte(0); // no filter
    for (var x = 0; x < w; x++) {
      final i = (y * w + x) * 4;
      raw
        ..addByte(rgba[i])
        ..addByte(rgba[i + 1])
        ..addByte(rgba[i + 2]);
    }
  }
  final out = BytesBuilder()
    ..add(const [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]);
  void chunk(String type, List<int> body) {
    final typed = [...type.codeUnits, ...body];
    out
      ..add(_u32(body.length))
      ..add(typed)
      ..add(_u32(_crc(typed)));
  }

  chunk('IHDR', [..._u32(w), ..._u32(h), 8, 2, 0, 0, 0]);
  chunk('IDAT', ZLibEncoder(level: 9).convert(raw.takeBytes()));
  chunk('IEND', const []);
  return out.takeBytes();
}

List<int> _u32(int v) => [v >> 24 & 255, v >> 16 & 255, v >> 8 & 255, v & 255];

final _crcTable = List<int>.generate(256, (n) {
  var c = n;
  for (var k = 0; k < 8; k++) {
    c = c & 1 == 1 ? 0xEDB88320 ^ (c >> 1) : c >> 1;
  }
  return c;
});

int _crc(List<int> bytes) {
  var c = 0xFFFFFFFF;
  for (final b in bytes) {
    c = _crcTable[(c ^ b) & 255] ^ (c >> 8);
  }
  return c ^ 0xFFFFFFFF;
}

Future<void> _write(
  String path,
  ui.Picture picture,
  int px, {
  bool opaque = false,
}) async {
  final image = await picture.toImage(px, px);
  File(path)
    ..createSync(recursive: true)
    ..writeAsBytesSync(await _png(image, opaque: opaque));
  image.dispose();
}

/// Draws [concept] large in a rounded square at ([x], [y]), with small
/// sizes underneath.
void _previewTile(ui.Canvas canvas, IconConcept concept, double x, double y) {
  const big = 480.0;
  canvas
    ..save()
    ..translate(x, y)
    ..clipRRect(
      ui.RRect.fromRectAndRadius(
        const ui.Rect.fromLTWH(0, 0, big, big),
        const ui.Radius.circular(big * 0.225),
      ),
    )
    ..drawPicture(drawIcon(const ui.Size.square(big), concept: concept))
    ..restore();
  var sx = x;
  for (final px in [120, 60, 29]) {
    canvas
      ..save()
      ..translate(sx, y + big + 30)
      ..clipRRect(
        ui.RRect.fromRectAndRadius(
          ui.Rect.fromLTWH(0, 0, px.toDouble(), px.toDouble()),
          ui.Radius.circular(px * 0.225),
        ),
      )
      ..drawPicture(drawIcon(ui.Size.square(px.toDouble()), concept: concept))
      ..restore();
    sx += px + 24;
  }
}

Future<void> _savePreview(
  String path,
  ui.Size size,
  void Function(ui.Canvas) paint,
) async {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder)
    ..drawRect(
      ui.Offset.zero & size,
      ui.Paint()..color = const ui.Color(0xFF2B2B33),
    );
  paint(canvas);
  final image = await recorder.endRecording().toImage(
    size.width.round(),
    size.height.round(),
  );
  File(path)
    ..createSync(recursive: true)
    ..writeAsBytesSync(await _png(image));
}

void main() {
  test('concepts', () async {
    await _savePreview(
      'build/app_icon_concepts.png',
      const ui.Size(1600, 700),
      (canvas) {
        var x = 40.0;
        for (final concept in IconConcept.values) {
          _previewTile(canvas, concept, x, 40);
          x += 520;
        }
      },
    );
  });

  test('generate', () async {
    const android = {
      'mdpi': 1.0,
      'hdpi': 1.5,
      'xhdpi': 2.0,
      'xxhdpi': 3.0,
      'xxxhdpi': 4.0,
    };
    const res = 'android/app/src/main/res';
    for (final MapEntry(key: dpi, value: k) in android.entries) {
      final legacy = (48 * k).round();
      await _write(
        '$res/mipmap-$dpi/ic_launcher.png',
        drawIcon(ui.Size.square(legacy.toDouble()), round: true),
        legacy,
      );
      // Adaptive layers are 108 dp, of which the middle 72 dp is seen and
      // the middle 66 dp is never cut off.
      final layer = (108 * k).round();
      final s = ui.Size.square(layer.toDouble());
      await _write(
        '$res/mipmap-$dpi/ic_launcher_background.png',
        drawIcon(s, front: false, viewShare: 72 / 108),
        layer,
        opaque: true,
      );
      await _write(
        '$res/mipmap-$dpi/ic_launcher_foreground.png',
        drawIcon(s, sky: false, viewShare: 72 / 108, frontShare: 0.92),
        layer,
      );
    }
    File('$res/mipmap-anydpi-v26/ic_launcher.xml')
      ..createSync(recursive: true)
      ..writeAsStringSync('''
<?xml version="1.0" encoding="utf-8"?>
<!-- Written by tool/gen_app_icon.dart. -->
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@mipmap/ic_launcher_background" />
    <foreground android:drawable="@mipmap/ic_launcher_foreground" />
</adaptive-icon>
''');

    // iOS: square and opaque; the system rounds the corners.
    const ios = 'ios/Runner/Assets.xcassets/AppIcon.appiconset';
    const iosIcons = {
      'Icon-App-20x20@1x.png': 20,
      'Icon-App-20x20@2x.png': 40,
      'Icon-App-20x20@3x.png': 60,
      'Icon-App-29x29@1x.png': 29,
      'Icon-App-29x29@2x.png': 58,
      'Icon-App-29x29@3x.png': 87,
      'Icon-App-40x40@1x.png': 40,
      'Icon-App-40x40@2x.png': 80,
      'Icon-App-40x40@3x.png': 120,
      'Icon-App-60x60@2x.png': 120,
      'Icon-App-60x60@3x.png': 180,
      'Icon-App-76x76@1x.png': 76,
      'Icon-App-76x76@2x.png': 152,
      'Icon-App-83.5x83.5@2x.png': 167,
      'Icon-App-1024x1024@1x.png': 1024,
    };
    for (final MapEntry(key: name, value: px) in iosIcons.entries) {
      await _write(
        '$ios/$name',
        drawIcon(ui.Size.square(px.toDouble())),
        px,
        opaque: true,
      );
    }

    // Web: rounded icons; maskable ones keep the picture in the safe circle.
    for (final px in [192, 512]) {
      final s = ui.Size.square(px.toDouble());
      await _write('web/icons/Icon-$px.png', drawIcon(s, round: true), px);
      await _write(
        'web/icons/Icon-maskable-$px.png',
        drawIcon(s, frontShare: 0.8),
        px,
        opaque: true,
      );
    }
    await _write(
      'web/favicon.png',
      drawIcon(const ui.Size.square(32), round: true),
      32,
    );

    // Preview: the 1024 icon and the adaptive icon as a circle.
    await _savePreview(
      'build/app_icon_preview.png',
      const ui.Size(1600, 1024),
      (canvas) {
        canvas
          ..save()
          ..clipRRect(
            ui.RRect.fromRectAndRadius(
              const ui.Rect.fromLTWH(0, 0, 1024, 1024),
              const ui.Radius.circular(230),
            ),
          )
          ..drawPicture(drawIcon(const ui.Size.square(1024)))
          ..restore()
          ..save()
          ..translate(1080, 40)
          ..clipPath(
            ui.Path()..addOval(const ui.Rect.fromLTWH(80, 80, 320, 320)),
          )
          ..drawPicture(
            drawIcon(
              const ui.Size.square(480),
              front: false,
              viewShare: 72 / 108,
            ),
          )
          ..drawPicture(
            drawIcon(
              const ui.Size.square(480),
              sky: false,
              viewShare: 72 / 108,
              frontShare: 0.92,
            ),
          )
          ..restore();
      },
    );
  });
}
