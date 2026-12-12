import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/audio/audio_providers.dart';
import 'package:smart_kids_doodle/core/audio/clip_player.dart';
import 'package:smart_kids_doodle/core/content/content_providers.dart';
import 'package:smart_kids_doodle/core/content/content_repository.dart';
import 'package:smart_kids_doodle/core/content/pack_assets.dart';
import 'package:smart_kids_doodle/core/db/app_database.dart';
import 'package:smart_kids_doodle/core/db/db_providers.dart';
import 'package:smart_kids_doodle/core/widgets/page_picture.dart';
import 'package:smart_kids_doodle/features/meet/meet_screen.dart';

import '../../core/audio/clip_player_test.dart' show FakeClips;
import '../../core/content/content_repository_test.dart' show DiskPackAssets;
import '../child_flow/child_flow_test.dart' show FakeAudio, settle;

void main() {
  late ContentRepository repo;
  late FakeAudio audio;

  Future<void> pumpMeet(
    WidgetTester tester,
    String cardId, {
    PackAssets? assets,
    ClipPlayer clips = const NoClipPlayer(),
  }) async {
    await tester.runAsync(() async {
      repo = await ContentRepository.load(assets ?? DiskPackAssets());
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
          clipPlayerProvider.overrideWithValue(clips),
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
    // On entry it says the letter, its first picture word and that the
    // pictures can be tapped (UX audit minor 18).
    expect(audio.spoken, ['A! A is for Apple. Tap the pictures!']);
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

  group("a picture card's sound (ADR-063)", () {
    const call = 'audio/animals/cat_call.m4a';

    testWidgets('a tap plays the recorded call, then the name, in turn', (
      tester,
    ) async {
      final clips = FakeClips({call});
      await pumpMeet(
        tester,
        'animals_cat',
        assets: CatCallAssets(),
        clips: clips,
      );
      expect(audio.spoken, ['Cat']); // The greeting says the name.

      audio.spoken.clear();
      await tester.tap(find.byKey(const Key('meet_glyph')));
      await tester.pump();
      expect(clips.played, [call]);
      expect(audio.spoken, isEmpty);

      await tester.tap(find.byKey(const Key('meet_glyph')));
      await tester.pump();
      expect(clips.played, [call]);
      expect(audio.spoken, ['Cat']);
    });

    testWidgets('a listed call that does not ship says the name', (
      tester,
    ) async {
      final clips = FakeClips();
      await pumpMeet(
        tester,
        'animals_cat',
        assets: CatCallAssets(),
        clips: clips,
      );
      audio.spoken.clear();
      await tester.tap(find.byKey(const Key('meet_glyph')));
      await tester.pump();
      expect(clips.played, isEmpty);
      expect(audio.spoken, ['Cat']);
    });

    testWidgets('a card without sounds says its name, as before', (
      tester,
    ) async {
      final clips = FakeClips({call});
      await pumpMeet(tester, 'animals_cat', clips: clips);
      audio.spoken.clear();
      await tester.tap(find.byKey(const Key('meet_glyph')));
      await tester.pump();
      expect(clips.played, isEmpty);
      expect(audio.spoken, ['Cat']);
    });

    testWidgets("a colour's recorded name replaces speech", (tester) async {
      final clips = FakeClips({'audio/colors/red.m4a'});
      await pumpMeet(tester, 'colors_red', clips: clips);
      expect(clips.played, ['audio/colors/red.m4a']);
      expect(audio.spoken, isEmpty);
    });
  });
}

/// The shipped packs with a recorded call listed on the cat, as a pack
/// would list one once it is recorded.
class CatCallAssets extends DiskPackAssets {
  @override
  Future<String> loadString(String path) async {
    final text = await super.loadString(path);
    if (!path.endsWith('/cards/animals_cat.json')) return text;
    final json = jsonDecode(text) as Map<String, dynamic>;
    json['sounds'] = {'en': 'audio/animals/cat_call.m4a'};
    return jsonEncode(json);
  }
}
