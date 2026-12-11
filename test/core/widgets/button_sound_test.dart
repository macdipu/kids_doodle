import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/widgets/button_sound.dart';
import 'package:smart_kids_doodle/core/widgets/game_button.dart';

void main() {
  testWidgets('a press plays the sound in scope; disabled buttons stay quiet', (
    tester,
  ) async {
    var clicks = 0;
    var presses = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: ButtonSound(
          onPress: () => clicks++,
          child: Column(
            children: [
              GameButton(
                key: const Key('on'),
                onPressed: () => presses++,
                child: const Icon(Icons.star),
              ),
              const GameButton(
                key: Key('off'),
                onPressed: null,
                child: Icon(Icons.star),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('on')));
    await tester.tap(find.byKey(const Key('off')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(presses, 1);
    expect(clicks, 1);
  });

  testWidgets('without a ButtonSound a press is silent and still works', (
    tester,
  ) async {
    var presses = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: GameButton(
          onPressed: () => presses++,
          child: const Icon(Icons.star),
        ),
      ),
    );
    await tester.tap(find.byType(GameButton));
    await tester.pump(const Duration(milliseconds: 300));
    expect(presses, 1);
  });
}
