import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/audio/audio_providers.dart';
import 'package:smart_kids_doodle/core/coloring/coloring_document.dart';
import 'package:smart_kids_doodle/core/coloring/palette.dart';
import 'package:smart_kids_doodle/core/content/content_providers.dart';
import 'package:smart_kids_doodle/core/content/content_repository.dart';
import 'package:smart_kids_doodle/core/db/app_database.dart';
import 'package:smart_kids_doodle/core/db/db_providers.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/progress/progress_providers.dart';
import 'package:smart_kids_doodle/features/coloring/coloring_controller.dart';
import 'package:smart_kids_doodle/features/coloring/coloring_screen.dart';

import '../../core/content/content_repository_test.dart' show DiskPackAssets;
import '../child_flow/child_flow_test.dart' show FakeAudio, settle;

void main() {
  testWidgets('tap-fill A: colours, undo, clear, completion and reward', (
    tester,
  ) async {
    late ContentRepository repo;
    await tester.runAsync(() async {
      repo = await ContentRepository.load(DiskPackAssets());
    });
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final audio = FakeAudio();
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        contentRepositoryProvider.overrideWith((ref) => repo),
        audioServiceProvider.overrideWithValue(audio),
      ],
    );
    addTearDown(container.dispose);
    await container.read(contentRepositoryProvider.future);
    final child = (await tester.runAsync(
      () => container
          .read(profileRepositoryProvider)
          .create(nickname: 'Kid', avatar: 'fox', ageBand: AgeBand.preK),
    ))!;
    await tester.runAsync(
      () => container.read(activeProfileProvider.notifier).select(child),
    );

    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) =>
              const ColoringScreen(pageId: 'page_latin_A', cardId: 'latin_A'),
        ),
        GoRoute(
          path: '/reward',
          builder: (_, _) => const SizedBox(key: Key('reward_stub')),
        ),
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    final ctrl = container.read(
      coloringControllerProvider('page_latin_A', 'latin_A').notifier,
    );
    final geo = ctrl.geometry!;
    final session = ctrl.session!;
    final origin = tester.getTopLeft(find.byKey(coloringCanvasKey));
    final fit = geo.fit(tester.getSize(find.byKey(coloringCanvasKey)));

    // A tappable canvas point inside each region.
    Offset pointIn(String id) {
      final r = geo.regions.firstWhere((r) => r.id == id);
      for (var y = r.bounds.top; y <= r.bounds.bottom; y += 6) {
        for (var x = r.bounds.left; x <= r.bounds.right; x += 6) {
          if (geo.hit(Offset(x, y)) == id)
            return origin + fit.toCanvas(Offset(x, y));
        }
      }
      throw StateError('no tappable point in $id');
    }

    // Picking a colour speaks its name.
    await tester.tap(find.byKey(const Key('swatch_3')));
    await tester.pump();
    expect(audio.spoken, contains('Green'));

    // Tap the first region green.
    await tester.tapAt(pointIn('r1'));
    await tester.pump();
    expect(
      (session.document.fills['r1']! as SolidFill).color,
      kidPalette[3].color,
    );
    expect(session.isComplete, isFalse);

    // Undo takes it back.
    await tester.tap(find.byKey(const Key('undo_button')));
    await tester.pump();
    expect(session.document.fills, isEmpty);
    expect(
      tester.widget<IconButton>(find.byKey(const Key('undo_button'))).onPressed,
      isNull,
    );

    // Clear asks with a picture; the cross keeps the work, the tick clears.
    await tester.tapAt(pointIn('r1'));
    await tester.pump();
    await tester.tap(find.byKey(const Key('clear_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm_no')));
    await tester.pumpAndSettle();
    expect(session.document.filledCount, 1);
    await tester.tap(find.byKey(const Key('clear_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm_yes')));
    await tester.pumpAndSettle();
    expect(session.document.fills, isEmpty);

    // Fill every region: the page completes and the child is rewarded.
    await tester.tapAt(pointIn('r1'));
    await tester.tap(find.byKey(const Key('swatch_4')));
    await tester.tapAt(pointIn('r2'));
    await settle(tester, rounds: 8);
    expect(session.isComplete, isTrue);
    expect(find.byKey(const Key('reward_stub')), findsOneWidget);

    final rows = (await tester.runAsync(
      () => db.select(db.cardProgress).get(),
    ))!;
    expect(rows.single.step, StepType.color.name);
    expect(rows.single.bestStars, 3);
  });
}
