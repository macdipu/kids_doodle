import 'package:drift/drift.dart' hide isNotNull, isNull;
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
import 'package:smart_kids_doodle/core/progress/progress_providers.dart';
import 'package:smart_kids_doodle/core/wardrobe/wardrobe_providers.dart';
import 'package:smart_kids_doodle/core/widgets/mascot.dart';

import '../../core/content/content_repository_test.dart' show DiskPackAssets;
import '../child_flow/child_flow_test.dart' show FakeAudio, settle;

void main() {
  testWidgets('buy with stars, locked items hint, owned items toggle', (
    tester,
  ) async {
    // A small phone in portrait, so the layout must fit.
    tester.view
      ..physicalSize = const Size(1080, 2220)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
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
        packAssetsProvider.overrideWithValue(DiskPackAssets()),
        audioServiceProvider.overrideWithValue(audio),
      ],
    );
    addTearDown(container.dispose);
    await container.read(contentRepositoryProvider.future);
    await tester.runAsync(() async {
      final kid = await container
          .read(profileRepositoryProvider)
          .create(nickname: 'Kid', avatar: 'fox', ageBand: AgeBand.kinder);
      await db
          .into(db.rewards)
          .insert(
            RewardsCompanion.insert(
              profileId: kid.id,
              totalStars: const Value(4),
              spendableStars: const Value(4),
            ),
          );
      await container.read(activeProfileProvider.notifier).select(kid);
    });
    final kidId = container.read(activeProfileProvider).value!.id;
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const App()),
    );
    container.read(routerProvider).go('/home');
    await settle(tester);
    expect(find.byKey(const Key('wardrobe_button')), findsOneWidget);

    container.read(routerProvider).go('/wardrobe');
    await settle(tester);

    String stars() =>
        tester.widget<Text>(find.byKey(const Key('wardrobe_stars'))).data!;
    List<String> wearing(String key) => [
      for (final i in tester.widget<Mascot>(find.byKey(Key(key))).wearing) i.id,
    ];
    expect(stars(), '4');
    expect(audio.spoken.last, contains('Doodle'));

    // The party hat costs two star pips; the crown (5) is locked.
    final hat = find.byKey(const Key('wardrobe_buy_wardrobe_party_hat'));
    expect(hat, findsOneWidget);
    expect(tester.getSize(hat).width, greaterThanOrEqualTo(72));
    expect(
      find.descendant(of: hat, matching: find.byIcon(Icons.star_rounded)),
      findsNWidgets(2),
    );
    final crown = find.byKey(const Key('wardrobe_locked_wardrobe_crown'));
    expect(crown, findsOneWidget);
    expect(
      find.descendant(of: crown, matching: find.byIcon(Icons.lock_rounded)),
      findsOneWidget,
    );

    // Locked: a gentle hint, nothing spent.
    await tester.tap(crown);
    await settle(tester, rounds: 3);
    expect(audio.spoken.last, contains('more stars'));
    expect(stars(), '4');

    // Affordable: bought, stars go down, Doodle wears it.
    await tester.tap(hat);
    await settle(tester);
    expect(stars(), '2');
    expect(audio.spoken.last, contains('party hat'));
    final owned = find.byKey(const Key('wardrobe_owned_wardrobe_party_hat'));
    expect(owned, findsOneWidget);
    expect(
      find.descendant(
        of: owned,
        matching: find.byKey(const Key('wardrobe_worn_tick')),
      ),
      findsOneWidget,
    );
    expect(wearing('wardrobe_mascot'), ['wardrobe_party_hat']);

    // Owned: off and on again for free.
    await tester.tap(owned);
    await settle(tester);
    expect(wearing('wardrobe_mascot'), isEmpty);
    expect(stars(), '2');
    await tester.tap(owned);
    await settle(tester);
    expect(wearing('wardrobe_mascot'), ['wardrobe_party_hat']);
    expect(stars(), '2');

    // Saved per child.
    final saved = await tester.runAsync(
      () => container.read(wardrobeServiceProvider).state(kidId),
    );
    expect(saved!.owned, {'wardrobe_party_hat'});
    expect(saved.stars, 2);

    // Home: Doodle wears it and the star count matches.
    container.read(routerProvider).go('/home');
    await settle(tester);
    expect(wearing('mascot'), ['wardrobe_party_hat']);
    expect(tester.widget<Text>(find.byKey(const Key('home_stars'))).data, '2');
  });
}
