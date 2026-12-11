// A child who taps the grown-ups lock by mistake can get back to play: the
// gate has a home button in the top-left corner, and the system back goes
// home instead of closing the app (UX audit 2026-12, FR-HOME-05).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/parent_gate/parent_gate_providers.dart';
import 'package:smart_kids_doodle/core/parent_gate/parent_gate_service.dart';
import 'package:smart_kids_doodle/features/parent_gate/parent_gate_screen.dart';

const _homeKey = Key('fake_home');

Future<void> _open(WidgetTester tester) async {
  final router = GoRouter(
    initialLocation: '/gate',
    routes: [
      GoRoute(
        path: '/home',
        builder: (_, _) => const Scaffold(body: SizedBox(key: _homeKey)),
      ),
      GoRoute(path: '/gate', builder: (_, _) => const ParentGateScreen()),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        parentGateServiceProvider.overrideWithValue(ParentGateService()),
      ],
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the home button leaves the gate for the home map', (
    tester,
  ) async {
    await _open(tester);
    final button = find.byKey(gateHomeKey);
    expect(button, findsOneWidget);
    final rect = tester.getRect(button);
    expect(rect.shortestSide, greaterThanOrEqualTo(64));
    expect(rect.left, lessThan(100), reason: 'home sits top-left');
    expect(rect.top, lessThan(120), reason: 'home sits top-left');

    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(find.byKey(_homeKey), findsOneWidget);
    expect(find.byType(ParentGateScreen), findsNothing);
  });

  testWidgets('system back on the gate goes home, not out of the app', (
    tester,
  ) async {
    await _open(tester);
    final handled = await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(handled, isTrue);
    expect(find.byKey(_homeKey), findsOneWidget);
  });
}
