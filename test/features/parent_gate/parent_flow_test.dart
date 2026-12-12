import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/app/app.dart';
import 'package:smart_kids_doodle/app/router.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/domain/profile_models.dart';
import 'package:smart_kids_doodle/core/parent_gate/parent_gate_providers.dart';
import 'package:smart_kids_doodle/core/parent_gate/parent_gate_service.dart';
import 'package:smart_kids_doodle/core/progress/profile_repository.dart';
import 'package:smart_kids_doodle/core/progress/progress_providers.dart';
import 'package:smart_kids_doodle/core/widgets/grown_ups_icon.dart';
import 'package:smart_kids_doodle/features/profile_select/profile_select_screen.dart';

/// In-memory stand-in so these tests need no database.
class FakeProfileRepository implements ProfileRepository {
  final _profiles = <ChildProfile>[];
  final _changes = StreamController<void>.broadcast();

  @override
  Future<List<ChildProfile>> all() async => List.of(_profiles);

  @override
  Stream<List<ChildProfile>> watchAll() async* {
    yield List.of(_profiles);
    await for (final _ in _changes.stream) {
      yield List.of(_profiles);
    }
  }

  @override
  Future<ChildProfile> create({
    required String nickname,
    required String avatar,
    required AgeBand ageBand,
    DateTime? now,
  }) async {
    if (_profiles.length >= ProfileRepository.maxProfiles) {
      throw const ProfileLimitReached();
    }
    final p = ChildProfile(
      id: 'p${_profiles.length}',
      nickname: nickname,
      avatar: avatar,
      ageBand: ageBand,
      createdAt: DateTime.utc(2026),
    );
    _profiles.add(p);
    _changes.add(null);
    return p;
  }

  @override
  Future<void> markUsed(String id, {DateTime? now}) async {}

  @override
  Future<void> delete(String id) async {
    _profiles.removeWhere((p) => p.id == id);
    _changes.add(null);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

Future<FakeProfileRepository> pumpApp(WidgetTester tester) async {
  final repo = FakeProfileRepository();
  final gate = ParentGateService(random: Random(1));
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        profileRepositoryProvider.overrideWithValue(repo),
        parentGateServiceProvider.overrideWithValue(gate),
      ],
      child: const App(),
    ),
  );
  return repo;
}

/// Opens the parent gate the way a grown-up does from a child screen.
Future<void> openGate(WidgetTester tester) async {
  await pumpApp(tester);
  final container = ProviderScope.containerOf(
    tester.element(find.byType(MaterialApp)),
  );
  container.read(routerProvider).go('/gate?next=%2Fparent');
  await tester.pumpAndSettle();
}

Future<void> typeAnswer(WidgetTester tester, int answer) async {
  for (final d in '$answer'.split('')) {
    await tester.tap(find.byKey(Key('pad_$d')));
  }
  await tester.pump();
}

int currentAnswer(WidgetTester tester) {
  final container = ProviderScope.containerOf(
    tester.element(find.byType(MaterialApp)),
  );
  return container.read(parentGateServiceProvider).challenge.answer;
}

void main() {
  testWidgets('the grown-ups button opens the gate, then Parent Zone', (
    tester,
  ) async {
    await openGate(tester);

    expect(find.byKey(const Key('gate_prompt')), findsOneWidget);
    expect(find.textContaining('Type '), findsOneWidget);

    await typeAnswer(tester, currentAnswer(tester));
    await tester.tap(find.byKey(const Key('pad_ok')));
    await tester.pumpAndSettle();
    expect(find.text('Children'), findsOneWidget);
  });

  testWidgets('three wrong answers lock the pad', (tester) async {
    await openGate(tester);

    for (var i = 0; i < 3; i++) {
      await typeAnswer(tester, currentAnswer(tester) + 1);
      await tester.tap(find.byKey(const Key('pad_ok')));
      await tester.pump();
    }
    expect(find.textContaining('Locked'), findsOneWidget);
    final pad = tester.widget<FilledButton>(
      find.descendant(
        of: find.byKey(const Key('pad_1')),
        matching: find.byType(FilledButton),
      ),
    );
    expect(pad.onPressed, isNull);
    // Let the lockout ticker be disposed with the widget tree.
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Parent Zone is unreachable without passing the gate', (
    tester,
  ) async {
    await pumpApp(tester);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    );
    // Direct navigation to /parent must bounce to the gate.
    final router = container.read(routerProvider);
    router.go('/parent');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('gate_prompt')), findsOneWidget);
  });

  testWidgets('add up to four children, the fifth is blocked; delete one', (
    tester,
  ) async {
    await openGate(tester);
    await typeAnswer(tester, currentAnswer(tester));
    await tester.tap(find.byKey(const Key('pad_ok')));
    await tester.pumpAndSettle();

    for (var i = 0; i < 4; i++) {
      await tester.tap(find.byKey(const Key('add_child')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('nickname_field')), 'Kid$i');
      await tester.pump();
      await tester.tap(find.byKey(const Key('save_profile')));
      await tester.pumpAndSettle();
    }
    expect(find.byType(ListTile), findsNWidgets(4));
    final add = tester.widget<FilledButton>(find.byKey(const Key('add_child')));
    expect(add.onPressed, isNull);

    await tester.tap(find.byKey(const Key('delete_p0')));
    await tester.pumpAndSettle();
    expect(find.textContaining('cannot be undone'), findsOneWidget);
    await tester.tap(find.byKey(const Key('confirm_delete')));
    await tester.pumpAndSettle();
    expect(find.byType(ListTile), findsNWidgets(3));
  });

  testWidgets(
    'with two children, play opens profile select with a lock button',
    (tester) async {
      final repo = await pumpApp(tester);
      await repo.create(nickname: 'A', avatar: 'bear', ageBand: AgeBand.kinder);
      await repo.create(nickname: 'B', avatar: 'owl', ageBand: AgeBand.preK);
      await tester.tap(find.byKey(const Key('splash_play')));
      await tester.pumpAndSettle();
      expect(find.byType(ProfileSelectScreen), findsOneWidget);
      expect(find.byKey(const Key('grownups_button')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('grownups_button')),
          matching: find.byIcon(grownUpsIcon),
        ),
        findsOneWidget,
      );
      expect(find.byType(Text), findsNothing);
    },
  );
}
