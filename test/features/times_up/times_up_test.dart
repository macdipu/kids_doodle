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
import 'package:smart_kids_doodle/core/screen_time/screen_time_providers.dart';
import 'package:smart_kids_doodle/core/widgets/grown_ups_icon.dart';
import 'package:smart_kids_doodle/features/home_map/home_map_screen.dart';
import 'package:smart_kids_doodle/features/times_up/times_up_screen.dart';

import '../../core/content/content_repository_test.dart' show DiskPackAssets;
import '../child_flow/child_flow_test.dart' show FakeAudio, settle;

void main() {
  testWidgets('time up sends child screens to the rest screen, then back', (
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
    container.read(routerProvider).go('/home');
    await settle(tester);
    expect(find.byType(HomeMapScreen), findsOneWidget);

    container.read(timesUpProvider.notifier).set(value: true);
    await settle(tester);
    expect(find.byType(TimesUpScreen), findsOneWidget);
    expect(find.byKey(const Key('times_up_moon')), findsOneWidget);

    // Child routes stay blocked.
    container.read(routerProvider).go('/home');
    await settle(tester);
    expect(find.byType(TimesUpScreen), findsOneWidget);

    // The grown-ups button is a gear, not the padlock that means "locked"
    // (UX audit minor 16).
    expect(
      find.descendant(
        of: find.byKey(const Key('times_up_grownups')),
        matching: find.byIcon(grownUpsIcon),
      ),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.lock_rounded), findsNothing);
    // The gate stays reachable so a grown-up can change the limit.
    await tester.tap(find.byKey(const Key('times_up_grownups')));
    await settle(tester);
    expect(find.byKey(const Key('gate_prompt')), findsOneWidget);

    // Time no longer up (limit raised): the rest screen leads back home.
    container.read(timesUpProvider.notifier).set(value: false);
    container.read(routerProvider).go('/timesup');
    await settle(tester);
    expect(find.byType(HomeMapScreen), findsOneWidget);
  });
}
