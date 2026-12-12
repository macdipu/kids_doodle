// NFR-03 (< 300 ms transitions), ADR-072: one short page transition on
// every platform.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/app/app.dart';
import 'package:smart_kids_doodle/app/kid_page_transitions.dart';

void main() {
  test('the app theme uses the kid transition on every platform', () {
    for (final platform in TargetPlatform.values) {
      expect(
        appTheme.pageTransitionsTheme.builders[platform],
        isA<KidPageTransitionsBuilder>(),
        reason: '$platform',
      );
    }
  });

  test('the transition is at most 250 ms both ways', () {
    const builder = KidPageTransitionsBuilder();
    expect(
      builder.transitionDuration,
      lessThanOrEqualTo(const Duration(milliseconds: 250)),
    );
    expect(
      builder.reverseTransitionDuration,
      lessThanOrEqualTo(const Duration(milliseconds: 250)),
    );
  });

  testWidgets('a pushed page has settled within 250 ms', (tester) async {
    final navigator = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigator,
        theme: appTheme,
        home: const Text('first'),
      ),
    );
    final route = MaterialPageRoute<void>(builder: (_) => const Text('next'));
    navigator.currentState!.push(route);
    await tester.pump();
    expect(route.transitionDuration, kKidTransitionDuration);
    expect(route.animation!.isCompleted, isFalse);

    await tester.pump(const Duration(milliseconds: 250));
    expect(route.animation!.isCompleted, isTrue);
    expect(find.text('next'), findsOneWidget);

    navigator.currentState!.pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('next'), findsNothing);
  });
}
