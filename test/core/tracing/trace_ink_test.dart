import 'dart:math';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/tracing/trace_ink.dart';

const side = 120;

/// A wavy line across the box, like a child's trace.
final List<Offset> wave = [
  for (var i = 0; i <= 40; i++)
    Offset(10 + i * 2.5, 60 + 30 * sin(i / 40 * 2 * pi)),
];

/// Draws [frames] successive states of the ink with one renderer, as the
/// trace screen does while a finger moves, and returns the last frame.
Future<Uint8List> render(
  TraceInkRenderer renderer,
  List<List<List<Offset>>> frames,
) async {
  // The session's ink lists are the same objects every frame; they grow.
  final ink = [for (final _ in frames.first) <Offset>[]];
  Uint8List? out;
  for (final frame in frames) {
    for (var i = 0; i < frame.length; i++) {
      ink[i]
        ..clear()
        ..addAll(frame[i]);
    }
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder)
      ..drawRect(
        const Rect.fromLTWH(0, 0, 120, 120),
        Paint()..color = const Color(0xFFFFFFFF),
      );
    renderer.paint(canvas, ink, 12);
    final picture = recorder.endRecording();
    final image = await picture.toImage(side, side);
    out = (await image.toByteData())!.buffer.asUint8List();
    image.dispose();
    picture.dispose();
  }
  return out!;
}

void main() {
  test('five inks, and anything else falls back to crayon', () {
    expect(traceInks, hasLength(5));
    expect(traceInks.toSet(), hasLength(5));
    for (final b in traceInks) {
      expect(traceInkOf(b), b);
    }
    expect(traceInkOf(BrushType.stamp), BrushType.crayon);
    expect(TraceInkRenderer(style: BrushType.sticker).style, BrushType.crayon);
  });

  test('every ink draws something, and each looks different', () async {
    final images = <BrushType, Uint8List>{};
    for (final b in traceInks) {
      images[b] = await render(TraceInkRenderer(style: b), [
        [wave],
      ]);
      final white = Uint8List(side * side * 4)
        ..fillRange(0, side * side * 4, 255);
      expect(listEquals(images[b], white), isFalse, reason: '$b drew nothing');
    }
    for (final a in traceInks) {
      for (final b in traceInks) {
        if (a.index >= b.index) continue;
        expect(
          listEquals(images[a], images[b]),
          isFalse,
          reason: '$a and $b look the same',
        );
      }
    }
  });

  test('ink built up frame by frame looks the same as drawn at once', () async {
    for (final b in traceInks) {
      final growing = [
        for (var n = 1; n <= wave.length; n += 7)
          [wave.sublist(0, n), <Offset>[]],
        [
          wave,
          const [Offset(50, 20)],
        ],
      ];
      final stepwise = await render(TraceInkRenderer(style: b), growing);
      final once = await render(TraceInkRenderer(style: b), [
        [
          wave,
          const [Offset(50, 20)],
        ],
      ]);
      expect(
        listEquals(stepwise, once),
        isTrue,
        reason: '$b cache drifted from a fresh draw',
      );
    }
  });

  test('changing the ink redraws the old strokes in the new ink', () async {
    final renderer = TraceInkRenderer();
    await render(renderer, [
      [wave],
    ]);
    renderer.style = BrushType.neon;
    final switched = await render(renderer, [
      [wave],
    ]);
    final fresh = await render(TraceInkRenderer(style: BrushType.neon), [
      [wave],
    ]);
    expect(listEquals(switched, fresh), isTrue);
  });
}
