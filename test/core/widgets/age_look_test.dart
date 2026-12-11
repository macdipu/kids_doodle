import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/widgets/age_look.dart';

void main() {
  testWidgets('AgeScaled draws its child bigger and taps still land', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: AgeScaled(
          scale: 1.2,
          child: Align(
            alignment: Alignment.topLeft,
            child: GestureDetector(
              key: const Key('box'),
              behavior: HitTestBehavior.opaque,
              onTap: () => taps++,
              child: const SizedBox(width: 100, height: 100),
            ),
          ),
        ),
      ),
    );
    final size = tester.getSize(find.byKey(const Key('box')));
    final rect = tester.getRect(find.byKey(const Key('box')));
    expect(size, const Size(100, 100)); // its own layout size
    expect(rect.width, closeTo(120, 0.01)); // drawn 20 % bigger
    await tester.tapAt(const Offset(110, 110)); // outside 100, inside 120
    expect(taps, 1);
  });

  testWidgets('scale 1 leaves the child as it is', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: AgeScaled(
          scale: 1,
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(key: Key('box'), width: 100, height: 100),
          ),
        ),
      ),
    );
    expect(tester.getRect(find.byKey(const Key('box'))).width, 100);
  });
}
