import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/app/app.dart';

void main() {
  testWidgets('splash shows a single large play button', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: App()));
    expect(find.byKey(const Key('splash_play')), findsOneWidget);
    expect(find.byType(Text), findsNothing);
  });
}
