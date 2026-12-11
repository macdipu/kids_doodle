import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/audio/audio_providers.dart';
import 'package:smart_kids_doodle/core/content/content_providers.dart';
import 'package:smart_kids_doodle/core/content/content_repository.dart';
import 'package:smart_kids_doodle/core/db/app_database.dart';
import 'package:smart_kids_doodle/core/db/db_providers.dart';
import 'package:smart_kids_doodle/core/widgets/page_picture.dart';
import 'package:smart_kids_doodle/features/meet/meet_screen.dart';

import '../../core/content/content_repository_test.dart' show DiskPackAssets;
import '../child_flow/child_flow_test.dart' show FakeAudio, settle;

void main() {
  late ContentRepository repo;
  late FakeAudio audio;

  Future<void> pumpMeet(WidgetTester tester, String cardId) async {
    await tester.runAsync(() async {
      repo = await ContentRepository.load(DiskPackAssets());
    });
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    audio = FakeAudio();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          contentRepositoryProvider.overrideWith((ref) => repo),
          audioServiceProvider.overrideWithValue(audio),
        ],
        child: MaterialApp(home: MeetScreen(cardId: cardId)),
      ),
    );
    await settle(tester);
  }

  /// Whether the picture word [word] draws a picture (not the fallback).
  bool drawsPicture(WidgetTester tester, String word) {
    final picture = find.byKey(Key('word_picture_$word'));
    expect(picture, findsOneWidget);
    return find
        .descendant(of: picture, matching: find.byType(CustomPaint))
        .evaluate()
        .isNotEmpty;
  }

  testWidgets('A: apple and ant are drawn; a tap says the word', (
    tester,
  ) async {
    await pumpMeet(tester, 'latin_A');
    expect(drawsPicture(tester, 'Apple'), isTrue);
    expect(drawsPicture(tester, 'Ant'), isTrue);
    expect(find.byIcon(Icons.image_rounded), findsNothing);
    expect(
      tester
          .widget<PagePicture>(find.byKey(const Key('word_picture_Apple')))
          .pageId,
      'page_fruits_apple',
    );

    audio.spoken.clear();
    await tester.tap(find.byKey(const Key('word_Apple')));
    await tester.pump();
    expect(audio.spoken, ['Apple']);
  });

  testWidgets('a word without a picture shows a speaker and still speaks', (
    tester,
  ) async {
    await pumpMeet(tester, 'latin_N');
    expect(drawsPicture(tester, 'Nest'), isTrue);
    expect(drawsPicture(tester, 'Nose'), isFalse);
    expect(
      find.descendant(
        of: find.byKey(const Key('word_picture_Nose')),
        matching: find.byIcon(Icons.volume_up_rounded),
      ),
      findsOneWidget,
    );

    audio.spoken.clear();
    await tester.tap(find.byKey(const Key('word_Nose')));
    await tester.pump();
    expect(audio.spoken, ['Nose']);
  });
}
