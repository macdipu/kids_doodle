import 'package:flutter_test/flutter_test.dart';
import 'package:smart_kids_doodle/core/coloring/palette.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/drawing/draw_stroke.dart';
import 'package:smart_kids_doodle/features/drawing/drawing_tool_set.dart';

void main() {
  test('2-3 gets 6 colours and 4 brushes, the stamp among them', () {
    final set = DrawingToolSet.forBand(AgeBand.toddler);
    expect(set.colors, hasLength(6));
    expect(set.brushes, hasLength(4));
    expect(set.brushes, contains(BrushType.stamp));
    expect(set.brushes.every(drawingBrushes.contains), isTrue);
    expect(set.colors.every((i) => i >= 0 && i < kidPalette.length), isTrue);
  });

  test('3-4 and 4-6 get every brush and colour', () {
    for (final band in [AgeBand.preK, AgeBand.kinder]) {
      final set = DrawingToolSet.forBand(band);
      expect(set.brushes, drawingBrushes);
      expect(set.colors, hasLength(kidPalette.length));
    }
  });
}
