import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/app/app.dart';
import 'package:smart_kids_doodle/app/router.dart';
import 'package:smart_kids_doodle/core/audio/audio_providers.dart';
import 'package:smart_kids_doodle/core/content/content_providers.dart';
import 'package:smart_kids_doodle/core/content/content_repository.dart';
import 'package:smart_kids_doodle/core/db/app_database.dart';
import 'package:smart_kids_doodle/core/db/db_providers.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/domain/profile_models.dart';
import 'package:smart_kids_doodle/core/progress/progress_providers.dart';
import 'package:smart_kids_doodle/features/trace/trace_screen.dart';

import '../../core/content/content_repository_test.dart' show DiskPackAssets;
import '../child_flow/child_flow_test.dart' show FakeAudio, settle;

/// Per-child settings reach the open child screen without a restart
/// (FR-PAR-03): left-handed mirrors the tool rails, reduce motion turns
/// animations off app-wide.
void main() {
  late ProviderContainer container;
  late ChildProfile child;

  Future<void> open(WidgetTester tester, String path) async {
    late ContentRepository repo;
    await tester.runAsync(() async {
      repo = await ContentRepository.load(DiskPackAssets());
    });
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        contentRepositoryProvider.overrideWith((ref) => repo),
        audioServiceProvider.overrideWithValue(FakeAudio()),
      ],
    );
    addTearDown(container.dispose);
    await container.read(contentRepositoryProvider.future);
    child = (await tester.runAsync(
      () => container
          .read(profileRepositoryProvider)
          .create(nickname: 'Kid', avatar: 'fox', ageBand: AgeBand.kinder),
    ))!;
    await tester.runAsync(
      () => container.read(activeProfileProvider.notifier).select(child),
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const App()),
    );
    container.read(routerProvider).go(path);
    await settle(tester, rounds: 3);
  }

  Future<void> change(
    WidgetTester tester,
    ProfileSettings Function(ProfileSettings) edit,
  ) async {
    child = child.copyWith(settings: edit(child.settings));
    container.read(activeProfileProvider.notifier).refresh(child);
    await tester.pump();
  }

  void useSize(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  testWidgets('left-handed moves the memory hint to the right corner', (
    tester,
  ) async {
    useSize(tester, const Size(800, 1200));
    await open(tester, '/card/latin_A/trace?mode=memory');
    final width = tester.view.physicalSize.width;
    expect(tester.getCenter(find.byKey(memoryHintKey)).dx, lessThan(width / 2));

    await change(tester, (s) => s.copyWith(leftHanded: true));
    expect(
      tester.getCenter(find.byKey(memoryHintKey)).dx,
      greaterThan(width / 2),
    );
  });

  testWidgets('left-handed moves the coloring tool rail to the right', (
    tester,
  ) async {
    // Landscape, so the tools stand in a side column.
    useSize(tester, const Size(1600, 1000));
    await open(tester, '/coloring/page_latin_A?card=latin_A');
    final tool = find.byKey(const Key('tool_fill'));
    expect(tester.getCenter(tool).dx, lessThan(400));

    await change(tester, (s) => s.copyWith(leftHanded: true));
    expect(tester.getCenter(tool).dx, greaterThan(1200));
  });

  testWidgets('left-handed puts the drawing tool dock on the right', (
    tester,
  ) async {
    // Landscape, so the dock stands in a side column (ADR-071).
    useSize(tester, const Size(1400, 1000));
    await open(tester, '/draw/new');
    final colourButton = find.byKey(const Key('dock_color'));
    final before = tester.getCenter(colourButton).dx;

    await change(tester, (s) => s.copyWith(leftHanded: true));
    await tester.pump();
    final after = tester.getCenter(colourButton).dx;
    expect(before, lessThan(400));
    expect(after, greaterThan(1000));
  });

  testWidgets('reduce motion disables animations for child screens', (
    tester,
  ) async {
    useSize(tester, const Size(800, 1200));
    await open(tester, '/card/latin_A/trace?mode=memory');
    bool disabled() => MediaQuery.disableAnimationsOf(
      tester.element(find.byKey(traceCanvasKey)),
    );
    expect(disabled(), isFalse);

    await change(tester, (s) => s.copyWith(reduceMotion: true));
    expect(disabled(), isTrue);
  });
}
