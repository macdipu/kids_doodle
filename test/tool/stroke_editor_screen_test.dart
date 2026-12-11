import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../tool/stroke_editor/main.dart';

/// The stroke editor's screen (FR-TRC-11, ADR-068) opens a shipped set
/// with its page, checks it against the glyph, reverses a stroke and
/// replays the trace to the end.
void main() {
  testWidgets('open latin_A, check, edit, simulate', (tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const StrokeEditorApp());
    await tester.pumpAndSettle();
    expect(find.text('Stroke editor: latin_new'), findsOneWidget);

    await tester.tap(find.byType(DropdownButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('script_latin/strokes/latin_A').last);
    await tester.pumpAndSettle();

    expect(find.text('Stroke editor: latin_A'), findsOneWidget);
    expect(find.text('script_latin/pages/page_latin_A'), findsOneWidget);
    expect(find.text('Every point is on the glyph.'), findsOneWidget);
    expect(find.text('22 pts'), findsNWidgets(2));

    await tester.tap(find.byTooltip('Reverse direction').first);
    await tester.pumpAndSettle();
    expect(find.byTooltip('Undo (Ctrl+Z)'), findsOneWidget);

    await tester.tap(find.text('Simulate trace'));
    for (var i = 0; i < 400; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      if (find
          .textContaining('Simulated trace: complete')
          .evaluate()
          .isNotEmpty) {
        break;
      }
    }
    expect(find.textContaining('Simulated trace: complete'), findsOneWidget);
  });
}
