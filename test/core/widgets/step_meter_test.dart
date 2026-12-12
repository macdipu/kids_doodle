// ADR-072: Meet and Watch show done or not, never 1 of 3 stars.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/widgets/star_meter.dart';
import 'package:smart_kids_doodle/core/widgets/step_meter.dart';

void main() {
  Future<void> pump(WidgetTester tester, StepType step, int stars) =>
      tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: StepMeter(step: step, stars: stars),
          ),
        ),
      );

  test('only Meet and Watch are unscored', () {
    expect(StepType.values.where((s) => !s.isScored), [
      StepType.meet,
      StepType.watch,
    ]);
  });

  testWidgets('Meet and Watch: a tick once done, a ring before', (
    tester,
  ) async {
    for (final step in [StepType.meet, StepType.watch]) {
      await pump(tester, step, 1);
      expect(find.byKey(const Key('step_meter_done')), findsOneWidget);
      expect(find.byIcon(Icons.check_rounded), findsOneWidget);
      expect(find.byType(StarMeter), findsNothing);

      await pump(tester, step, 0);
      expect(find.byKey(const Key('step_meter_todo')), findsOneWidget);
      expect(find.byIcon(Icons.check_rounded), findsNothing);
    }
  });

  testWidgets('scored steps keep their stars', (tester) async {
    await pump(tester, StepType.dotTrace, 2);
    expect(find.byType(StarMeter), findsOneWidget);
    expect(find.byIcon(Icons.star_rounded), findsNWidgets(2));
  });
}
