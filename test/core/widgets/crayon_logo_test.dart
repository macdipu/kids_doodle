import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/widgets/crayon_logo.dart';

/// RGBA pixels of the logo drawn at one moment of its intro.
Future<Uint8List> _frame({
  double scribble = 1,
  List<double> crayons = const [1, 1, 1],
}) async {
  const side = 120.0;
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  const all = Rect.fromLTWH(0, 0, side, side);
  paintCrayonLogoBackground(canvas, all, all);
  paintCrayonLogo(
    canvas,
    Rect.fromCenter(
      center: all.center,
      width: side * crayonLogoShare,
      height: side * crayonLogoShare,
    ),
    scribble: scribble,
    crayons: crayons,
  );
  final image = await recorder.endRecording().toImage(120, 120);
  final data = await image.toByteData();
  image.dispose();
  return data!.buffer.asUint8List();
}

int _changed(Uint8List a, Uint8List b) {
  var n = 0;
  for (var i = 0; i < a.length; i += 4) {
    if (a[i] != b[i] || a[i + 1] != b[i + 1] || a[i + 2] != b[i + 2]) n++;
  }
  return n;
}

Widget _host(Widget child, {bool reduceMotion = false}) => MediaQuery(
  data: MediaQueryData(disableAnimations: reduceMotion),
  child: Directionality(
    textDirection: TextDirection.ltr,
    child: Center(child: child),
  ),
);

void main() {
  group('paintCrayonLogo', () {
    test('the scribble draws itself bit by bit', () async {
      const hidden = [0.0, 0.0, 0.0];
      final none = await _frame(scribble: 0, crayons: hidden);
      final half = await _frame(scribble: 0.5, crayons: hidden);
      final full = await _frame(crayons: hidden);
      expect(_changed(none, half), greaterThan(0));
      expect(_changed(half, full), greaterThan(0));
      expect(_changed(none, full), greaterThan(_changed(none, half)));
    });

    test('each crayon springs in on its own', () async {
      final none = await _frame(scribble: 0, crayons: const [0, 0, 0]);
      final blue = await _frame(scribble: 0, crayons: const [1, 0, 0]);
      final all = await _frame(scribble: 0);
      expect(_changed(none, blue), greaterThan(0));
      expect(_changed(blue, all), greaterThan(0));
    });

    test('an overshooting spring still draws', () async {
      final over = await _frame(crayons: const [1.15, 1.1, 1.05]);
      expect(_changed(await _frame(), over), greaterThan(0));
    });
  });

  group('CrayonLogo', () {
    testWidgets('plays its intro once and then rests', (tester) async {
      await tester.pumpWidget(_host(const CrayonLogo()));
      // It waits 400 ms, then plays for 2.6 s.
      await tester.pump(const Duration(milliseconds: 450));
      expect(tester.hasRunningAnimations, isTrue);
      await tester.pump(const Duration(seconds: 3));
      // Looping sway is off in tests (flutter_test_config.dart).
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('with reduced motion it shows the finished logo at once', (
      tester,
    ) async {
      await tester.pumpWidget(_host(const CrayonLogo(), reduceMotion: true));
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('a tap reaches onTap', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        _host(CrayonLogo(key: const Key('logo'), onTap: () => taps++)),
      );
      await tester.tap(find.byKey(const Key('logo')));
      expect(taps, 1);
    });
  });
}
