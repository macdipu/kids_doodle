import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/app/router.dart';
import 'package:smart_kids_doodle/core/backup/backup_providers.dart';
import 'package:smart_kids_doodle/core/content/content_providers.dart';
import 'package:smart_kids_doodle/core/content/content_repository.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/domain/profile_models.dart';
import 'package:smart_kids_doodle/core/progress/progress_providers.dart';
import 'package:smart_kids_doodle/features/parent_zone/print_sheets_screen.dart';

import '../../core/content/content_repository_test.dart' show DiskPackAssets;
import '../parent_gate/parent_flow_test.dart'
    show currentAnswer, openGate, pumpApp, typeAnswer;
import 'backup_screen_test.dart' show FakeFiles, settle;

void main() {
  testWidgets('print sheets are only reachable through the parent gate', (
    tester,
  ) async {
    await pumpApp(tester);
    final router = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    ).read(routerProvider);
    router.go('/parent/print');
    await tester.pumpAndSettle();
    expect(find.byType(PrintSheetsScreen), findsNothing);
    expect(find.byKey(const Key('gate_prompt')), findsOneWidget);

    await typeAnswer(tester, currentAnswer(tester));
    await tester.tap(find.byKey(const Key('pad_ok')));
    await tester.pumpAndSettle();
    expect(find.byType(PrintSheetsScreen), findsOneWidget);
  });

  testWidgets('Parent Zone opens the print screen', (tester) async {
    await openGate(tester);
    await typeAnswer(tester, currentAnswer(tester));
    await tester.tap(find.byKey(const Key('pad_ok')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('open_print')));
    await tester.tap(find.byKey(const Key('open_print')));
    await tester.pumpAndSettle();
    expect(find.byType(PrintSheetsScreen), findsOneWidget);
  });

  testWidgets('pick a set and a child, make the PDF, hand it to the OS', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final content = (await tester.runAsync(
      () => ContentRepository.load(DiskPackAssets()),
    ))!;
    final kid = ChildProfile(
      id: 'p1',
      nickname: 'Mia',
      avatar: 'fox',
      ageBand: AgeBand.preK,
      createdAt: DateTime.utc(2026),
    );
    final files = FakeFiles();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          contentRepositoryProvider.overrideWith((ref) async => content),
          profilesProvider.overrideWith((ref) => Stream.value([kid])),
          backupFilesProvider.overrideWithValue(files),
        ],
        child: const MaterialApp(home: PrintSheetsScreen()),
      ),
    );
    await tester.pump();
    await tester.pump();

    for (final s in ['uppercase', 'lowercase', 'numbers', 'shapes']) {
      expect(find.byKey(Key('print_set_$s')), findsOneWidget);
    }
    await tester.tap(find.byKey(const Key('print_set_lowercase')));
    await tester.tap(find.byKey(const Key('print_paper_letter')));
    await tester.tap(find.byKey(const Key('print_child_p1')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('print_generate')));
    await settle(tester);

    expect(files.savedName, 'tracing-lowercase.pdf');
    final pdf = files.saved!;
    expect(ascii.decode(pdf.sublist(0, 5)), '%PDF-');
    expect(find.text('Sheets ready.'), findsOneWidget);
  });

  testWidgets('a cancelled share shows no notice', (tester) async {
    final content = (await tester.runAsync(
      () => ContentRepository.load(DiskPackAssets()),
    ))!;
    final files = FakeFiles()..saveResult = false;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          contentRepositoryProvider.overrideWith((ref) async => content),
          profilesProvider.overrideWith((ref) => Stream.value(const [])),
          backupFilesProvider.overrideWithValue(files),
        ],
        child: const MaterialApp(home: PrintSheetsScreen()),
      ),
    );
    await tester.pump();
    // No children: no name choice.
    expect(find.byKey(const Key('print_child_none')), findsNothing);
    await tester.tap(find.byKey(const Key('print_generate')));
    await settle(tester);
    expect(files.saved, isNull);
    expect(find.byKey(const Key('print_message')), findsNothing);
  });
}
