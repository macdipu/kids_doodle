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
import 'package:smart_kids_doodle/core/db/progress_dao.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/domain/profile_models.dart';
import 'package:smart_kids_doodle/core/progress/progress_providers.dart';
import 'package:smart_kids_doodle/core/progress/progress_service.dart';
import 'package:smart_kids_doodle/features/reward/reward_providers.dart';

import '../../core/content/content_repository_test.dart' show DiskPackAssets;
import '../child_flow/child_flow_test.dart' show FakeAudio, settle;

void main() {
  testWidgets('daily gift shows, opens, then stays gone until tomorrow', (
    tester,
  ) async {
    late ContentRepository repo;
    await tester.runAsync(() async {
      repo = await ContentRepository.load(DiskPackAssets());
    });
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    var now = DateTime(2026, 12, 11, 10);
    final audio = FakeAudio();

    // One app run: a fresh container over the same database, as after a
    // restart.
    Future<ProviderContainer> launch(ChildProfile? child) async {
      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          contentRepositoryProvider.overrideWith((ref) => repo),
          audioServiceProvider.overrideWithValue(audio),
          progressServiceProvider.overrideWithValue(
            ProgressService(ProgressDao(db), clock: () => now),
          ),
        ],
      );
      addTearDown(container.dispose);
      await container.read(contentRepositoryProvider.future);
      final kid =
          child ??
          (await tester.runAsync(
            () => container
                .read(profileRepositoryProvider)
                .create(
                  nickname: 'Kid',
                  avatar: 'fox',
                  ageBand: AgeBand.kinder,
                ),
          ))!;
      await tester.runAsync(
        () => container.read(activeProfileProvider.notifier).select(kid),
      );
      await tester.pumpWidget(
        UncontrolledProviderScope(container: container, child: const App()),
      );
      container.read(routerProvider).go('/home');
      await settle(tester);
      return container;
    }

    var container = await launch(null);
    final child = container.read(activeProfileProvider).value!;
    final gift = find.byKey(const Key('daily_gift'));
    expect(gift, findsOneWidget);
    expect(tester.getSize(gift).width, greaterThanOrEqualTo(72));
    expect(tester.widget<Text>(find.byKey(const Key('home_stars'))).data, '0');

    // Tap: it bursts into stars, says so, then is gone.
    await tester.tap(gift);
    await settle(tester, rounds: 3);
    expect(find.byKey(const Key('daily_gift_opening')), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byKey(const Key('daily_gift_star')), findsNWidgets(3));
    expect(audio.spoken.last, contains('present'));
    await settle(tester, rounds: 16);
    expect(gift, findsNothing);
    expect(find.byKey(const Key('daily_gift_opening')), findsNothing);
    expect(
      tester.widget<Text>(find.byKey(const Key('home_stars'))).data,
      '${ProgressService.dailyGiftStars}',
    );

    // Rebuilt (away and back, provider reloaded): still gone.
    container.read(routerProvider).go('/stickers');
    await settle(tester, rounds: 3);
    container.read(routerProvider).go('/home');
    container.invalidate(dailyGiftReadyProvider);
    await settle(tester);
    expect(find.byKey(const Key('island_abcForest')), findsOneWidget);
    expect(gift, findsNothing);

    // Restart later the same day: still gone.
    now = DateTime(2026, 12, 11, 22);
    container = await launch(child);
    expect(find.byKey(const Key('island_abcForest')), findsOneWidget);
    expect(gift, findsNothing);

    // Next local day: a new gift.
    now = DateTime(2026, 12, 12, 7);
    container = await launch(child);
    expect(gift, findsOneWidget);
  });
}
