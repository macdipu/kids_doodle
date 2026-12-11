// The gate's keypad stays reachable on a phone in landscape (FR-PAR-01):
// on a 915 x 412 screen the last two rows used to be cut off.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/parent_gate/parent_gate_providers.dart';
import 'package:smart_kids_doodle/core/parent_gate/parent_gate_service.dart';
import 'package:smart_kids_doodle/features/parent_gate/parent_gate_screen.dart';

void main() {
  for (final size in const [Size(412, 915), Size(915, 412)]) {
    testWidgets('every key is on screen at $size', (tester) async {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            parentGateServiceProvider.overrideWithValue(ParentGateService()),
          ],
          child: const MaterialApp(home: ParentGateScreen()),
        ),
      );
      await tester.pump();
      final screen = Offset.zero & size;
      for (final key in [
        'gate_prompt',
        for (var d = 0; d <= 9; d++) 'pad_$d',
        'pad_back',
        'pad_ok',
      ]) {
        final rect = tester.getRect(find.byKey(Key(key)));
        expect(
          screen.intersect(rect),
          rect,
          reason: '$key at $rect is not inside $screen',
        );
      }
      expect(tester.takeException(), isNull);
    });
  }
}
