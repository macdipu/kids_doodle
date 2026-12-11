import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/drawing/draw_stroke.dart';
import 'package:smart_kids_doodle/features/drawing/widgets/drawing_painter.dart';

DrawStroke stroke(int seed) => DrawStroke(
  brush: BrushType.chalk,
  color: 0xFFE53935,
  width: 0.05,
  points: const [Offset(0.2, 0.3), Offset(0.6, 0.5)],
  times: const [0, 10],
  seed: seed,
);

void main() {
  test('snapshot hands out the baked image only while it is current', () {
    final cache = StrokeCache();
    addTearDown(cache.dispose);
    final a = stroke(1);
    final b = stroke(2);
    expect(cache.snapshot('white', [a]), isNull, reason: 'nothing baked yet');

    final baked = cache.image(const Size(100, 100), 2, 'white', [a])!;
    final snap = cache.snapshot('white', [a])!;
    expect(snap.isCloneOf(baked), isTrue);
    expect((snap.width, snap.height), (200, 200));
    // The caller's handle is its own: disposing it keeps the cache's.
    snap.dispose();
    expect(baked.debugDisposed, isFalse);

    expect(cache.snapshot('white', [a, b]), isNull, reason: 'new stroke');
    expect(cache.snapshot('sky', [a]), isNull, reason: 'new background');
    expect(cache.snapshot('white', [b]), isNull, reason: 'other stroke');

    cache.dispose();
    expect(cache.snapshot('white', [a]), isNull, reason: 'disposed');
  });
}
