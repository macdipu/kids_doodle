import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/app/app.dart';
import 'package:smart_kids_doodle/app/router.dart';
import 'package:smart_kids_doodle/core/parent_gate/parent_gate_providers.dart';
import 'package:smart_kids_doodle/core/parent_gate/parent_gate_service.dart';
import 'package:smart_kids_doodle/core/progress/progress_providers.dart';
import 'package:smart_kids_doodle/features/parent_zone/parent_zone_screen.dart';
import 'package:smart_kids_doodle/features/parent_zone/privacy_policy_screen.dart';

import '../parent_gate/parent_flow_test.dart'
    show FakeProfileRepository, currentAnswer, typeAnswer;

const _policy = '''
# Test Policy

Effective date: today

## What the app keeps

- A nickname only.

Nothing leaves the device.
''';

Future<void> _pump(
  WidgetTester tester, {
  Future<String> Function()? policy,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        profileRepositoryProvider.overrideWithValue(FakeProfileRepository()),
        parentGateServiceProvider.overrideWithValue(
          ParentGateService(random: Random(1)),
        ),
        privacyPolicyTextProvider.overrideWith(
          (ref) => (policy ?? () async => _policy)(),
        ),
      ],
      child: const App(),
    ),
  );
}

GoRouter _router(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(MaterialApp)))
        .read(routerProvider);

Future<void> _passGate(WidgetTester tester) async {
  await typeAnswer(tester, currentAnswer(tester));
  await tester.tap(find.byKey(const Key('pad_ok')));
  await tester.pumpAndSettle();
}

void main() {
  test('the policy asset is bundled and has every section', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final text = await rootBundle.loadString(privacyPolicyAsset);
    for (final heading in const [
      '# Smart Kids Doodle Privacy Policy',
      '## What the app keeps on your device',
      '## What the app does not do',
      '## The voice',
      '## Backups and exported files',
      "## Children's privacy",
      '## Deleting information',
      '## Changes to this policy',
      '## Contact us',
    ]) {
      expect(text, contains(heading));
    }
  });

  testWidgets('the policy is only reachable through the parent gate', (
    tester,
  ) async {
    await _pump(tester);
    final router = _router(tester);
    router.go('/parent/privacy');
    await tester.pumpAndSettle();
    expect(find.byType(PrivacyPolicyScreen), findsNothing);
    expect(find.byKey(const Key('gate_prompt')), findsOneWidget);

    await _passGate(tester);
    expect(find.byType(PrivacyPolicyScreen), findsOneWidget);
  });

  testWidgets('Parent Zone opens the policy, which renders and goes back', (
    tester,
  ) async {
    await _pump(tester);
    final router = _router(tester);
    router.go('/gate?next=%2Fparent');
    await tester.pumpAndSettle();
    await _passGate(tester);

    await tester.ensureVisible(find.byKey(const Key('open_privacy')));
    await tester.tap(find.byKey(const Key('open_privacy')));
    await tester.pumpAndSettle();
    expect(find.byType(PrivacyPolicyScreen), findsOneWidget);
    expect(find.text('Test Policy'), findsOneWidget);
    expect(find.text('What the app keeps'), findsOneWidget);
    expect(find.text('A nickname only.'), findsOneWidget);
    expect(find.text('Nothing leaves the device.'), findsOneWidget);
    // Markdown markers are not shown.
    expect(find.textContaining('##'), findsNothing);

    await tester.tap(find.byKey(const Key('privacy_back')));
    await tester.pumpAndSettle();
    expect(find.byType(ParentZoneScreen), findsOneWidget);
  });

  testWidgets('a missing policy shows a parent-only notice, not a crash', (
    tester,
  ) async {
    await _pump(
      tester,
      policy: () async => throw FlutterError('missing asset'),
    );
    final router = _router(tester);
    router.go('/gate?next=%2Fparent%2Fprivacy');
    await tester.pumpAndSettle();
    await _passGate(tester);
    expect(find.byKey(const Key('privacy_failed')), findsOneWidget);
  });
}
