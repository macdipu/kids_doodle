import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/widgets/game_button.dart';

Widget _host(Widget child) => MaterialApp(
  home: Scaffold(body: Center(child: child)),
);

void main() {
  testWidgets('a tap calls onPressed; the target keeps its full size', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      _host(
        GameButton(
          key: const Key('b'),
          icon: Icons.home_rounded,
          onPressed: () => taps++,
        ),
      ),
    );
    expect(tester.getSize(find.byKey(const Key('b'))), const Size(72, 72));
    await tester.tap(find.byKey(const Key('b')));
    await tester.pumpAndSettle();
    expect(taps, 1);
    expect(find.byType(Text), findsNothing);
  });

  testWidgets('a null onPressed ignores taps', (tester) async {
    await tester.pumpWidget(
      _host(
        const GameButton(
          key: Key('b'),
          icon: Icons.lock_rounded,
          onPressed: null,
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('b')));
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(find.byKey(const Key('b'))),
      isNot(matchesSemantics(isEnabled: true)),
    );
  });
}
