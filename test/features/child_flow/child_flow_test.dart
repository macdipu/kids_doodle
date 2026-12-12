import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/app/app.dart';
import 'package:smart_kids_doodle/app/router.dart';
import 'package:smart_kids_doodle/core/audio/audio_providers.dart';
import 'package:smart_kids_doodle/core/audio/audio_service.dart';
import 'package:smart_kids_doodle/core/content/content_providers.dart';
import 'package:smart_kids_doodle/core/content/content_repository.dart';
import 'package:smart_kids_doodle/core/db/app_database.dart';
import 'package:smart_kids_doodle/core/db/db_providers.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/progress/progress_providers.dart';
import 'package:smart_kids_doodle/core/widgets/game_button.dart';

import '../../core/content/content_repository_test.dart' show DiskPackAssets;

class FakeAudio implements AudioService {
  final spoken = <String>[];

  @override
  Future<void> speak(String text, {String? language}) async => spoken.add(text);

  @override
  Future<void> stop() async {}
}

/// Alternates real waits (for DB work) with pumps (for the fake clock).
Future<void> settle(WidgetTester tester, {int rounds = 8}) async {
  for (var i = 0; i < rounds; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}

bool isEnabled(WidgetTester tester, String key) =>
    tester.widget<GameButton>(find.byKey(Key(key))).onPressed != null;

void main() {
  testWidgets('home -> picker -> hub -> meet -> watch unlocks dot trace', (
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

    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const App()),
    );
    container.read(routerProvider).go('/home');
    await settle(tester);

    // Home map shows the worlds that have content: letters, numbers,
    // shapes and colours.
    expect(find.byKey(const Key('island_abcForest')), findsOneWidget);
    expect(find.byKey(const Key('island_beach123')), findsOneWidget);
    expect(find.byKey(const Key('island_shapeMountain')), findsOneWidget);
    expect(find.byKey(const Key('island_colorLake')), findsOneWidget);
    expect(find.byKey(const Key('island_artStudio')), findsNothing);
    await tester.tap(find.byKey(const Key('island_abcForest')));
    await settle(tester);

    // Picker: letters with no stars yet.
    expect(find.byKey(const Key('card_latin_A')), findsOneWidget);
    await tester.tap(find.byKey(const Key('card_latin_A')));
    await settle(tester);

    // Hub: six steps; meet/watch open, tracing locked, color/play locked.
    expect(find.byKey(const Key('hub_glyph')), findsOneWidget);
    expect(isEnabled(tester, 'step_meet'), isTrue);
    expect(isEnabled(tester, 'step_watch'), isTrue);
    expect(isEnabled(tester, 'step_dotTrace'), isFalse);
    // A 3–4 child traces with dots only: no free trace step (ADR-029).
    expect(find.byKey(const Key('step_freeTrace')), findsNothing);
    expect(isEnabled(tester, 'step_color'), isFalse);
    expect(isEnabled(tester, 'step_play'), isFalse);

    // Meet: the letter and its word are spoken, the next arrow returns to
    // the hub.
    await tester.tap(find.byKey(const Key('step_meet')));
    await settle(tester);
    expect(audio.spoken, contains('A! A is for Apple. Tap the pictures!'));
    await tester.tap(find.byKey(const Key('next_button')));
    await settle(tester);
    expect(find.byKey(const Key('hub_glyph')), findsOneWidget);
    expect(isEnabled(tester, 'step_dotTrace'), isFalse); // needs watch

    // Watch: the hand animates, then the next arrow unlocks dot trace.
    await tester.tap(find.byKey(const Key('step_watch')));
    await settle(tester, rounds: 2);
    expect(find.byKey(const Key('watch_canvas')), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
    await tester.tap(find.byKey(const Key('next_button')));
    await settle(tester);
    expect(isEnabled(tester, 'step_dotTrace'), isTrue);
    expect(find.byKey(const Key('step_freeTrace')), findsNothing);
    // Meet and Watch cannot go better or worse: the hub shows them done
    // with a tick, not 1 of 3 stars (ADR-072).
    expect(find.byKey(const Key('step_meter_done')), findsNWidgets(2));

    final rows = (await tester.runAsync(
      () => db.select(db.cardProgress).get(),
    ))!;
    expect(rows.map((r) => r.step).toSet(), {'meet', 'watch'});

    // No text on any child screen except the glyph itself.
    expect(find.byType(AppBar), findsNothing);
  });
}
