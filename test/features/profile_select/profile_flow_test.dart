import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/app/app.dart';
import 'package:smart_kids_doodle/core/audio/audio_providers.dart';
import 'package:smart_kids_doodle/core/content/content_providers.dart';
import 'package:smart_kids_doodle/core/content/content_repository.dart';
import 'package:smart_kids_doodle/core/db/app_database.dart';
import 'package:smart_kids_doodle/core/db/db_providers.dart';
import 'package:smart_kids_doodle/core/db/profile_dao.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/progress/profile_repository.dart';
import 'package:smart_kids_doodle/core/progress/progress_providers.dart';
import 'package:smart_kids_doodle/features/home_map/home_map_screen.dart';
import 'package:smart_kids_doodle/features/profile_select/start_play.dart';

import '../../core/content/content_repository_test.dart' show DiskPackAssets;
import '../child_flow/child_flow_test.dart' show FakeAudio;

void main() {
  testWidgets('one child: play goes straight to the home map', (tester) async {
    late ContentRepository repo;
    await tester.runAsync(() async {
      repo = await ContentRepository.load(DiskPackAssets());
    });
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    // A live drift stream needs the fake clock to advance before the next
    // write can run, so the list is fixed here; selecting still writes to DB.
    final child = (await tester.runAsync(
      () =>
          ProfileRepository(ProfileDao(db))
              .create(nickname: 'Buddy', avatar: 'fox', ageBand: AgeBand.preK),
    ))!;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          contentRepositoryProvider.overrideWith((ref) => repo),
          profilesProvider.overrideWith((ref) => Stream.value([child])),
        ],
        child: const App(),
      ),
    );

    await tester.runAsync(() async {
      await tester.tap(find.byKey(const Key('splash_play')));
      await Future<void>.delayed(const Duration(milliseconds: 600));
    });
    await tester.pumpAndSettle();

    expect(find.byType(HomeMapScreen), findsOneWidget);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(HomeMapScreen)),
    );
    expect(container.read(activeProfileProvider).value?.id, child.id);
  });

  testWidgets('no child yet: play makes a default child and opens the map', (
    tester,
  ) async {
    late ContentRepository repo;
    await tester.runAsync(() async {
      repo = await ContentRepository.load(DiskPackAssets());
    });
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          contentRepositoryProvider.overrideWith((ref) => repo),
          audioServiceProvider.overrideWithValue(FakeAudio()),
        ],
        child: const App(),
      ),
    );

    await tester.runAsync(() async {
      await tester.tap(find.byKey(const Key('splash_play')));
      await Future<void>.delayed(const Duration(milliseconds: 600));
    });
    await tester.pumpAndSettle();

    expect(find.byType(HomeMapScreen), findsOneWidget);
    final kids = (await tester.runAsync(
      () => ProfileRepository(ProfileDao(db)).all(),
    ))!;
    expect(kids.map((k) => k.nickname), [defaultNickname]);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(HomeMapScreen)),
    );
    expect(container.read(activeProfileProvider).value?.id, kids.single.id);
  });

  testWidgets('tapping an avatar says the nickname; the last child is ringed', (
    tester,
  ) async {
    late ContentRepository repo;
    await tester.runAsync(() async {
      repo = await ContentRepository.load(DiskPackAssets());
    });
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final audio = FakeAudio();
    final profiles = ProfileRepository(ProfileDao(db));
    final kids = (await tester.runAsync(() async {
      final a = await profiles.create(
        nickname: 'Ada',
        avatar: 'fox',
        ageBand: AgeBand.preK,
      );
      final b = await profiles.create(
        nickname: 'Bo',
        avatar: 'owl',
        ageBand: AgeBand.kinder,
      );
      await profiles.markUsed(b.id); // Bo played last
      return [a, b];
    }))!;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          contentRepositoryProvider.overrideWith((ref) => repo),
          audioServiceProvider.overrideWithValue(audio),
          profilesProvider.overrideWith((ref) => Stream.value(kids)),
        ],
        child: const App(),
      ),
    );
    await tester.runAsync(() async {
      await tester.tap(find.byKey(const Key('splash_play')));
      await Future<void>.delayed(const Duration(milliseconds: 600));
    });
    await tester.pumpAndSettle();

    // Exactly one ring, on Bo.
    expect(find.byKey(const Key('last_used_ring')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(Key('profile_${kids[1].id}')),
        matching: find.byKey(const Key('last_used_ring')),
      ),
      findsOneWidget,
    );

    await tester.runAsync(() async {
      await tester.tap(find.byKey(Key('profile_${kids[0].id}')));
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pumpAndSettle();
    expect(audio.spoken.first, 'Ada');
    expect(find.byType(HomeMapScreen), findsOneWidget);
  });
}
