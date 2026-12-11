// Draws the app icon in code and writes every launcher size: Android
// (legacy and adaptive layers), iOS and web. The icon is Doodle, the app's
// buddy, as a glossy 3D figure holding a crayon, with two clouds and
// sparkles on a sunny background. Nothing is traced from other art, so
// the icon is original and redrawn at each size, never scaled down.
//
//   flutter test tool/gen_app_icon.dart
//
// It runs under `flutter test` because drawing needs `dart:ui`. A preview
// of every size goes to build/app_icon_preview.png.
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';

// Colours from GameColors, so the icon matches the app.
const _purple = ui.Color(0xFFA560E8);
const _pink = ui.Color(0xFFFF6FAE);
const _blue = ui.Color(0xFF1CB0F6);
const _ink = ui.Color(0xFF3B2A4D);
const _white = ui.Color(0xFFFFFFFF);

/// Paints [c] lighter (positive [t]) or darker (negative [t]) by mixing it
/// with white or black.
ui.Color _shade(ui.Color c, double t) =>
    ui.Color.lerp(c, t >= 0 ? _white : const ui.Color(0xFF000000), t.abs())!;

ui.Paint _blurred(ui.Color color, double sigma) => ui.Paint()
  ..color = color
  ..maskFilter = ui.MaskFilter.blur(ui.BlurStyle.normal, sigma);

/// The sky: a warm radial glow with soft rays, two clouds and sparkles.
/// [view] is the part of the canvas that will be seen; the glow fills the
/// whole canvas, the rest is placed inside [view].
void paintBackground(ui.Canvas canvas, ui.Size size, ui.Rect view) {
  final w = view.width;
  ui.Offset at(double x, double y) =>
      view.topLeft + ui.Offset(x * w, y * view.height);
  final all = ui.Offset.zero & size;

  canvas.drawRect(
    all,
    ui.Paint()
      ..shader = ui.Gradient.radial(
        at(0.5, 0.42),
        w * 0.78,
        const [
          ui.Color(0xFFFFF4B0),
          ui.Color(0xFFFFCF3A),
          ui.Color(0xFFFF9419),
        ],
        const [0, 0.5, 1],
      ),
  );

  // Sun rays, very faint, for depth.
  final rays = ui.Path();
  final hub = at(0.5, 0.42);
  const n = 14;
  for (var i = 0; i < n; i++) {
    final a0 = i * 2 * math.pi / n;
    final a1 = a0 + math.pi / n;
    rays
      ..moveTo(hub.dx, hub.dy)
      ..lineTo(hub.dx + math.cos(a0) * w * 2, hub.dy + math.sin(a0) * w * 2)
      ..lineTo(hub.dx + math.cos(a1) * w * 2, hub.dy + math.sin(a1) * w * 2)
      ..close();
  }
  canvas.drawPath(rays, ui.Paint()..color = const ui.Color(0x16FFFFFF));

  _cloud(canvas, at(0.16, 0.7), w * 0.13);
  _cloud(canvas, at(0.84, 0.7), w * 0.13);

  _sparkle(canvas, at(0.16, 0.24), w * 0.05);
  _sparkle(canvas, at(0.86, 0.2), w * 0.035);
  _sparkle(canvas, at(0.1, 0.46), w * 0.025);
}

/// A puffy cloud: overlapping balls lit from above, over a soft shadow.
void _cloud(ui.Canvas canvas, ui.Offset c, double s) {
  final balls = [
    (const ui.Offset(-0.62, 0.18), 0.42),
    (const ui.Offset(-0.18, -0.2), 0.56),
    (const ui.Offset(0.36, -0.04), 0.48),
    (const ui.Offset(0.72, 0.24), 0.34),
    (const ui.Offset(0.05, 0.3), 0.46),
  ];
  for (final (o, r) in balls) {
    canvas.drawCircle(
      c + (o + const ui.Offset(0.04, 0.16)) * s,
      r * s,
      _blurred(const ui.Color(0x40B04A00), s * 0.1),
    );
  }
  final fill = ui.Paint()
    ..shader = ui.Gradient.linear(
      c + ui.Offset(0, -0.8 * s),
      c + ui.Offset(0, 0.75 * s),
      const [_white, ui.Color(0xFFFFFFFF), ui.Color(0xFFD7E6F7)],
      const [0, 0.45, 1],
    );
  for (final (o, r) in balls) {
    canvas.drawCircle(c + o * s, r * s, fill);
  }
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

/// A crayon standing on [base] and pointing along [angle] (0 is straight
/// up, positive turns right): a shaded cylinder with a paper wrapper and a
/// cone tip.
void _crayon(
  ui.Canvas canvas,
  ui.Offset base,
  double angle,
  double width,
  double length,
  ui.Color colour,
) {
  final half = width / 2;
  final tip = width * 0.95;
  canvas
    ..save()
    ..translate(base.dx, base.dy)
    ..rotate(angle);
  final across = ui.Gradient.linear(
    ui.Offset(-half, 0),
    ui.Offset(half, 0),
    [_shade(colour, 0.35), colour, _shade(colour, -0.3)],
    const [0, 0.45, 1],
  );
  // Tip: a cone with a flat, worn point.
  canvas
    ..drawPath(
      ui.Path()
        ..moveTo(-half * 0.92, -length)
        ..lineTo(half * 0.92, -length)
        ..lineTo(half * 0.22, -length - tip)
        ..lineTo(-half * 0.22, -length - tip)
        ..close(),
      ui.Paint()..shader = across,
    )
    // Body.
    ..drawRRect(
      ui.RRect.fromLTRBR(
        -half,
        -length,
        half,
        0,
        ui.Radius.circular(width * 0.18),
      ),
      ui.Paint()..shader = across,
    );
  // Paper wrapper: a lighter band edged in darker lines.
  final wrap = ui.Rect.fromLTRB(-half, -length * 0.72, half, -length * 0.18);
  canvas
    ..drawRect(
      wrap,
      ui.Paint()
        ..shader = ui.Gradient.linear(
          ui.Offset(-half, 0),
          ui.Offset(half, 0),
          [_shade(colour, 0.6), _shade(colour, 0.3), _shade(colour, -0.1)],
          const [0, 0.45, 1],
        ),
    )
    ..drawLine(
      wrap.topLeft,
      wrap.topRight,
      ui.Paint()
        ..color = _shade(colour, -0.35)
        ..strokeWidth = width * 0.09,
    )
    ..drawLine(
      wrap.bottomLeft,
      wrap.bottomRight,
      ui.Paint()
        ..color = _shade(colour, -0.35)
        ..strokeWidth = width * 0.09,
    )
    // Shine down the left side.
    ..drawLine(
      ui.Offset(-half * 0.5, -length * 0.95),
      ui.Offset(-half * 0.5, -length * 0.08),
      ui.Paint()
        ..color = const ui.Color(0x80FFFFFF)
        ..strokeWidth = width * 0.14
        ..strokeCap = ui.StrokeCap.round,
    )
    ..restore();
}

/// A limb: a rounded bar from [root] along [angle] (0 hangs straight down,
/// as in the app's mascot), shaded across its width.
void _arm(ui.Canvas canvas, ui.Offset root, double angle, double r) {
  canvas
    ..save()
    ..translate(root.dx, root.dy)
    ..rotate(angle)
    ..drawRRect(
      ui.RRect.fromLTRBR(
        -r * 0.16,
        0,
        r * 0.16,
        r * 0.66,
        ui.Radius.circular(r * 0.16),
      ),
      ui.Paint()
        ..shader = ui.Gradient.linear(
          ui.Offset(-r * 0.16, 0),
          ui.Offset(r * 0.16, 0),
          [_shade(_purple, 0.25), _purple, _shade(_purple, -0.3)],
          const [0, 0.4, 1],
        ),
    )
    ..restore();
}

/// The hand at the end of an arm drawn by [_arm].
ui.Offset _handOf(ui.Offset root, double angle, double r) =>
    root + ui.Offset(-math.sin(angle), math.cos(angle)) * (r * 0.6);

/// Doodle, cheering, with a crayon raised, fitted into the square [box].
void paintDoodle(ui.Canvas canvas, ui.Rect box) {
  final b = box.width;
  final r = b * 0.3;
  final c = box.center + ui.Offset(0, b * 0.13);

  // Ground shadow.
  canvas.drawOval(
    ui.Rect.fromCenter(
      center: c + ui.Offset(0, r * 1.08),
      width: r * 1.75,
      height: r * 0.34,
    ),
    _blurred(const ui.Color(0x55803000), r * 0.08),
  );

  // Feet.
  for (final dx in [-0.42, 0.42]) {
    final foot = ui.Rect.fromCenter(
      center: c + ui.Offset(r * dx, r * 0.93),
      width: r * 0.64,
      height: r * 0.36,
    );
    canvas.drawOval(
      foot,
      ui.Paint()
        ..shader = ui.Gradient.radial(
          foot.center + ui.Offset(-r * 0.08, -r * 0.08),
          r * 0.4,
          [_shade(_purple, -0.05), _shade(_purple, -0.4)],
        ),
    );
  }

  // Arms, both up: the left waves, the right holds a crayon.
  const leftAngle = 2.45;
  const rightAngle = -2.3;
  final leftRoot = c + ui.Offset(-r * 0.8, -r * 0.02);
  final rightRoot = c + ui.Offset(r * 0.8, -r * 0.02);
  _arm(canvas, leftRoot, leftAngle, r);
  final hand = _handOf(rightRoot, rightAngle, r);
  // The crayon runs through the fist, so the hand drawn next grips it.
  _crayon(
    canvas,
    hand + ui.Offset(-r * 0.13, r * 0.27),
    0.45,
    r * 0.3,
    r * 0.9,
    _blue,
  );
  _arm(canvas, rightRoot, rightAngle, r);
  for (final h in [_handOf(leftRoot, leftAngle, r), hand]) {
    canvas.drawCircle(
      h,
      r * 0.19,
      ui.Paint()
        ..shader = ui.Gradient.radial(
          h + ui.Offset(-r * 0.06, -r * 0.07),
          r * 0.24,
          [_shade(_purple, 0.3), _purple, _shade(_purple, -0.25)],
          const [0, 0.5, 1],
        ),
    );
  }

  // Antenna: a stalk with a small crayon on top, Doodle's trademark.
  final stalkTop = c + ui.Offset(r * 0.2, -r * 1.3);
  canvas.drawLine(
    c + ui.Offset(0, -r * 0.85),
    stalkTop,
    ui.Paint()
      ..color = _shade(_purple, -0.3)
      ..strokeWidth = r * 0.1
      ..strokeCap = ui.StrokeCap.round,
  );
  _crayon(
    canvas,
    stalkTop + ui.Offset(0, r * 0.04),
    0.15,
    r * 0.24,
    r * 0.2,
    _pink,
  );

  // Body: a lit sphere with a dark outline, bounce light and a shine.
  final body = ui.Rect.fromCircle(center: c, radius: r);
  canvas
    ..drawOval(
      body.inflate(r * 0.035),
      ui.Paint()..color = _shade(_purple, -0.5),
    )
    ..drawOval(
      body,
      ui.Paint()
        ..shader = ui.Gradient.radial(
          c + ui.Offset(-r * 0.32, -r * 0.42),
          r * 1.5,
          [
            const ui.Color(0xFFDDBCFF),
            _purple,
            _shade(_purple, -0.28),
            _shade(_purple, -0.5),
          ],
          const [0, 0.36, 0.78, 1],
        ),
    )
    ..save()
    ..clipPath(ui.Path()..addOval(body))
    // Warm light bounced up from the ground.
    ..drawOval(
      ui.Rect.fromCenter(
        center: c + ui.Offset(r * 0.1, r * 0.95),
        width: r * 1.5,
        height: r * 0.55,
      ),
      _blurred(const ui.Color(0x55FFB86B), r * 0.14),
    )
    ..restore();

  // Belly.
  final belly = ui.Rect.fromCenter(
    center: c + ui.Offset(0, r * 0.44),
    width: r * 1.08,
    height: r * 0.78,
  );
  canvas.drawOval(
    belly,
    ui.Paint()
      ..shader = ui.Gradient.radial(
        belly.center + ui.Offset(-r * 0.15, -r * 0.2),
        r * 0.7,
        const [
          ui.Color(0xFFF5EBFF),
          ui.Color(0xFFDCC0FF),
          ui.Color(0xFFB98BEF),
        ],
        const [0, 0.55, 1],
      ),
  );

  // Shine on the top left of the body.
  canvas
    ..save()
    ..translate(c.dx - r * 0.42, c.dy - r * 0.56)
    ..rotate(-0.6)
    ..drawOval(
      ui.Rect.fromCenter(
        center: ui.Offset.zero,
        width: r * 0.5,
        height: r * 0.26,
      ),
      _blurred(const ui.Color(0xB3FFFFFF), r * 0.05),
    )
    ..restore()
    ..drawCircle(
      c + ui.Offset(-r * 0.62, -r * 0.42),
      r * 0.055,
      ui.Paint()..color = const ui.Color(0xE6FFFFFF),
    );

  // Eyes: glossy balls with big pupils and two glints each.
  for (final dx in [-0.35, 0.35]) {
    final e = c + ui.Offset(r * dx, -r * 0.2);
    final eye = ui.Rect.fromCenter(
      center: e,
      width: r * 0.44,
      height: r * 0.54,
    );
    final pupil = e + ui.Offset(r * 0.02, r * 0.06);
    canvas
      ..drawOval(
        eye.inflate(r * 0.02),
        ui.Paint()..color = _shade(_purple, -0.45),
      )
      ..drawOval(
        eye,
        ui.Paint()
          ..shader = ui.Gradient.radial(
            e + ui.Offset(-r * 0.06, -r * 0.1),
            r * 0.32,
            const [_white, _white, ui.Color(0xFFD6CBE6)],
            const [0, 0.5, 1],
          ),
      )
      ..drawCircle(
        pupil,
        r * 0.15,
        ui.Paint()
          ..shader = ui.Gradient.radial(
            pupil + ui.Offset(-r * 0.04, -r * 0.05),
            r * 0.17,
            const [ui.Color(0xFF6A4E85), _ink, ui.Color(0xFF1E1428)],
            const [0, 0.55, 1],
          ),
      )
      ..drawCircle(
        pupil + ui.Offset(r * 0.05, -r * 0.06),
        r * 0.055,
        ui.Paint()..color = _white,
      )
      ..drawCircle(
        pupil + ui.Offset(-r * 0.05, r * 0.06),
        r * 0.025,
        ui.Paint()..color = const ui.Color(0xCCFFFFFF),
      );
  }

  // Cheeks.
  for (final dx in [-0.64, 0.64]) {
    canvas.drawCircle(
      c + ui.Offset(r * dx, r * 0.13),
      r * 0.13,
      _blurred(const ui.Color(0x99FF6FAE), r * 0.04),
    );
  }

  // Open, happy mouth with a tongue.
  final m = c + ui.Offset(0, r * 0.1);
  final mouth = ui.Path()
    ..moveTo(m.dx - r * 0.25, m.dy)
    ..quadraticBezierTo(m.dx, m.dy - r * 0.05, m.dx + r * 0.25, m.dy)
    ..quadraticBezierTo(m.dx, m.dy + r * 0.48, m.dx - r * 0.25, m.dy)
    ..close();
  canvas
    ..drawPath(mouth, ui.Paint()..color = _ink)
    ..save()
    ..clipPath(mouth)
    ..drawOval(
      ui.Rect.fromCenter(
        center: m + ui.Offset(0, r * 0.27),
        width: r * 0.3,
        height: r * 0.2,
      ),
      ui.Paint()..color = _pink,
    )
    ..restore();
}

/// The whole icon on [size]: sky, then Doodle filling [doodleShare] of the
/// view. [round] clips it to a rounded square (legacy Android, web).
ui.Picture drawIcon(
  ui.Size size, {
  bool sky = true,
  bool doodle = true,
  double viewShare = 1,
  double doodleShare = 0.8,
  bool round = false,
}) {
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
  if (sky) paintBackground(canvas, size, view);
  if (doodle) {
    final side = view.width * doodleShare;
    paintDoodle(
      canvas,
      ui.Rect.fromCenter(
        center: view.center + ui.Offset(0, view.height * 0.01),
        width: side,
        height: side,
      ),
    );
  }
  return recorder.endRecording();
}

Future<ui.Image> _render(ui.Picture picture, int px) => picture.toImage(px, px);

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
  final image = await _render(picture, px);
  File(path)
    ..createSync(recursive: true)
    ..writeAsBytesSync(await _png(image, opaque: opaque));
  image.dispose();
}

void main() {
  test('generate app icons', () async {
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
        drawIcon(s, doodle: false, viewShare: 72 / 108),
        layer,
        opaque: true,
      );
      await _write(
        '$res/mipmap-$dpi/ic_launcher_foreground.png',
        drawIcon(s, sky: false, viewShare: 72 / 108),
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

    // Web: rounded icons, maskable ones with Doodle inside the safe circle.
    for (final px in [192, 512]) {
      final s = ui.Size.square(px.toDouble());
      await _write('web/icons/Icon-$px.png', drawIcon(s, round: true), px);
      await _write(
        'web/icons/Icon-maskable-$px.png',
        drawIcon(s, doodleShare: 0.68),
        px,
        opaque: true,
      );
    }
    await _write(
      'web/favicon.png',
      drawIcon(const ui.Size.square(32), round: true),
      32,
    );

    // Preview: the 1024 icon, an adaptive circle, and small sizes.
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder)
      ..drawRect(
        const ui.Rect.fromLTWH(0, 0, 1600, 1024),
        ui.Paint()..color = const ui.Color(0xFF2B2B33),
      )
      ..save()
      ..clipRRect(
        ui.RRect.fromRectAndRadius(
          const ui.Rect.fromLTWH(0, 0, 1024, 1024),
          const ui.Radius.circular(230),
        ),
      )
      ..drawPicture(drawIcon(const ui.Size.square(1024)))
      ..restore()
      // Adaptive icon as a launcher shows it in a circle.
      ..save()
      ..translate(1080, 40)
      ..clipPath(ui.Path()..addOval(const ui.Rect.fromLTWH(80, 80, 320, 320)))
      ..drawPicture(
        drawIcon(const ui.Size.square(480), doodle: false, viewShare: 72 / 108),
      )
      ..drawPicture(
        drawIcon(const ui.Size.square(480), sky: false, viewShare: 72 / 108),
      )
      ..restore();
    var x = 1080.0;
    for (final px in [180, 120, 60, 29]) {
      canvas
        ..save()
        ..translate(x, 560)
        ..clipRRect(
          ui.RRect.fromRectAndRadius(
            ui.Rect.fromLTWH(0, 0, px.toDouble(), px.toDouble()),
            ui.Radius.circular(px * 0.225),
          ),
        )
        ..drawPicture(drawIcon(ui.Size.square(px.toDouble())))
        ..restore();
      x += px + 24;
    }
    final preview = await recorder.endRecording().toImage(1600, 1024);
    File('build/app_icon_preview.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(await _png(preview));
  });
}
