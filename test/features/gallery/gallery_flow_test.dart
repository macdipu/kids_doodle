import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/app/app.dart';
import 'package:smart_kids_doodle/app/router.dart';
import 'package:smart_kids_doodle/core/artwork/artwork_repository.dart';
import 'package:smart_kids_doodle/core/audio/audio_providers.dart';
import 'package:smart_kids_doodle/core/coloring/coloring_document.dart';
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
  testWidgets('colour, autosave, find it in the gallery, resume it', (
    tester,
  ) async {
    late ContentRepository repo;
    await tester.runAsync(() async {
      repo = await ContentRepository.load(DiskPackAssets());
    });
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        contentRepositoryProvider.overrideWith((ref) => repo),
        audioServiceProvider.overrideWithValue(FakeAudio()),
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

    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const App()),
    );
    final router = container.read(routerProvider);
    router.go('/coloring/page_latin_A?card=latin_A');
    await settle(tester, rounds: 3);

    // Colour one of the two regions; nothing is saved yet.
    final ctrl = container.read(
      coloringControllerProvider('page_latin_A', 'latin_A').notifier,
    );
    final geo = ctrl.geometry!;
    final origin = tester.getTopLeft(find.byKey(coloringCanvasKey));
    final fit = geo.fit(tester.getSize(find.byKey(coloringCanvasKey)));
    final r1 = geo.regions.first;
    late Offset inside;
    for (var y = r1.bounds.top; y < r1.bounds.bottom; y += 6) {
      for (var x = r1.bounds.left; x < r1.bounds.right; x += 6) {
        if (geo.hit(Offset(x, y)) == r1.id) inside = Offset(x, y);
      }
    }
    await tester.tapAt(origin + fit.toCanvas(inside));
    await tester.pump();
    expect(await tester.runAsync(() => db.select(db.artworks).get()), isEmpty);

    // After the autosave delay the artwork is written.
    await tester.pump(
      ColoringController.autosaveDelay + const Duration(seconds: 1),
    );
    await settle(tester, rounds: 6);
    final rows = (await tester.runAsync(() => db.select(db.artworks).get()))!;
    expect(rows, hasLength(1));
    expect(
      rows.single.id,
      ArtworkRepository.coloringId(child.id, 'page_latin_A'),
    );
    expect(rows.single.thumbPng.length, greaterThan(100));

    // The gallery shows it; tapping continues the page with the fill restored.
    router.go('/gallery');
    await settle(tester);
    final tile = find.byKey(Key('art_${rows.single.id}'));
    expect(tile, findsOneWidget);
    await tester.tap(tile);
    await settle(tester, rounds: 10);
    final resumed = container.read(
      coloringControllerProvider('page_latin_A', 'latin_A').notifier,
    );
    expect(resumed.session!.document.fills.keys, [r1.id]);
    expect(
      (resumed.session!.document.fills[r1.id]! as SolidFill).color,
      isA<Color>(),
    );
  });
}
