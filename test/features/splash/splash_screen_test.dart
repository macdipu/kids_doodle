import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/app/app.dart';
import 'package:smart_kids_doodle/core/audio/audio_providers.dart';
import 'package:smart_kids_doodle/core/audio/audio_unlock.dart';
import 'package:smart_kids_doodle/core/content/content_providers.dart';
import 'package:smart_kids_doodle/core/content/content_repository.dart';
import 'package:smart_kids_doodle/core/db/app_database.dart';
import 'package:smart_kids_doodle/core/db/db_providers.dart';
import 'package:smart_kids_doodle/features/home_map/home_map_screen.dart';

import '../../core/audio/audio_unlock_test.dart' show CountingPrimer;
import '../../core/content/content_repository_test.dart' show DiskPackAssets;
import '../child_flow/child_flow_test.dart' show FakeAudio;

void main() {
  testWidgets('splash shows a single large play button', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: App()));
    expect(find.byKey(const Key('splash_play')), findsOneWidget);
    expect(find.byType(Text), findsNothing);
  });

  testWidgets('play unlocks audio once and still opens the map (FR-ONB-01)', (
    tester,
  ) async {
    late ContentRepository repo;
    await tester.runAsync(() async {
      repo = await ContentRepository.load(DiskPackAssets());
    });
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final primer = CountingPrimer();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          contentRepositoryProvider.overrideWith((ref) => repo),
          audioServiceProvider.overrideWithValue(FakeAudio()),
          audioUnlockProvider.overrideWithValue(AudioUnlock([primer])),
        ],
        child: const App(),
      ),
    );

    await tester.runAsync(() async {
      await tester.tap(find.byKey(const Key('splash_play')));
      expect(primer.calls, 1);
      await Future<void>.delayed(const Duration(milliseconds: 600));
    });
    await tester.pumpAndSettle();

    expect(find.byType(HomeMapScreen), findsOneWidget);
    expect(primer.calls, 1);
  });
}
