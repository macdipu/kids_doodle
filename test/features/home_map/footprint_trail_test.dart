import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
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
import 'package:smart_kids_doodle/core/widgets/game_motion.dart';
import 'package:smart_kids_doodle/features/home_map/next_activity.dart';
import 'package:smart_kids_doodle/features/home_map/widgets/footprint_trail.dart';
import 'package:smart_kids_doodle/features/meet/meet_screen.dart';
import 'package:smart_kids_doodle/features/watch/watch_screen.dart';

import '../../core/content/content_repository_test.dart' show DiskPackAssets;
import '../child_flow/child_flow_test.dart' show FakeAudio, settle;

void main() {
  /// Opens the home map for a fresh 4–6 child; [before] may record
  /// progress first. Returns the container.
  Future<ProviderContainer> openHome(
    WidgetTester tester, {
    List<Override> overrides = const [],
    Future<void> Function(ProviderContainer, String profileId)? before,
  }) async {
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
        ...overrides,
      ],
    );
    addTearDown(container.dispose);
    await container.read(contentRepositoryProvider.future);
    final child = (await tester.runAsync(
      () => container
          .read(profileRepositoryProvider)
          .create(nickname: 'Kid', avatar: 'fox', ageBand: AgeBand.kinder),
    ))!;
    if (before != null) {
      await tester.runAsync(() => before(container, child.id));
    }
    await tester.runAsync(
      () => container.read(activeProfileProvider.notifier).select(child),
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const App()),
    );
    container.read(routerProvider).go('/home');
    await settle(tester);
    return container;
  }

  testWidgets('fresh child: the trail leads to A and opens Meet', (
    tester,
  ) async {
    await openHome(tester);

    expect(find.byKey(const Key('footprint_trail')), findsOneWidget);
    final go = find.byKey(const Key('next_go'));
    expect(go, findsOneWidget);
    // A primary target (rule 4).
    final size = tester.getSize(go);
    expect(size.width, greaterThanOrEqualTo(72));
    expect(size.height, greaterThanOrEqualTo(72));
    // The button sits on the ABC tile's bottom-right corner.
    final tile = tester.getRect(find.byKey(const Key('island_abcForest')));
    expect(tile.contains(tester.getCenter(go)), isTrue);
    // No words: the button is a paw; its badge shows only the card's glyph.
    expect(find.descendant(of: go, matching: find.byType(Text)), findsNothing);
    final trail = find.byType(FootprintTrail);
    final texts = tester.widgetList<Text>(
      find.descendant(of: trail, matching: find.byType(Text)),
    );
    expect(texts.map((t) => t.data).toSet(), {'A'});

    await tester.tap(go);
    await settle(tester);
    expect(find.byType(MeetScreen), findsOneWidget);
  });

  testWidgets('after Meet the go button opens Watch', (tester) async {
    await openHome(
      tester,
      before: (container, profileId) => container
          .read(progressServiceProvider)
          .recordResult(
            ActivityResult(
              id: 'r1',
              profileId: profileId,
              cardId: 'latin_A',
              step: StepType.meet,
              activity: ActivityType.meet,
              stars: 1,
              durationSec: 3,
              playedAt: DateTime.utc(2026, 12, 11),
            ),
          ),
    );

    await tester.tap(find.byKey(const Key('next_go')));
    await settle(tester);
    expect(find.byType(WatchScreen), findsOneWidget);
  });

  testWidgets('nothing left: no trail, no go button', (tester) async {
    await openHome(
      tester,
      overrides: [nextActivityProvider.overrideWith((ref) async => null)],
    );

    expect(find.byKey(const Key('island_abcForest')), findsOneWidget);
    expect(find.byKey(const Key('footprint_trail')), findsNothing);
    expect(find.byKey(const Key('next_go')), findsNothing);
  });

  testWidgets('reduce motion: the trail stands still', (tester) async {
    // Tests run with looping motion off; turn it on so only the platform's
    // reduce-motion flag can stop the trail.
    ambientMotionEnabled = true;
    addTearDown(() => ambientMotionEnabled = false);
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await openHome(tester);

    expect(find.byKey(const Key('next_go')), findsOneWidget);
    // Nothing loops, so no frame is left scheduled.
    await tester.pump(const Duration(seconds: 1));
    expect(tester.binding.hasScheduledFrame, isFalse);
  });
}
