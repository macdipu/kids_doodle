import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_kids_doodle/core/audio/audio_providers.dart';
import 'package:smart_kids_doodle/core/audio/audio_service.dart';
import 'package:smart_kids_doodle/core/audio/voice.dart';
import 'package:smart_kids_doodle/core/content/alphabet_filter.dart';
import 'package:smart_kids_doodle/core/content/content_providers.dart';
import 'package:smart_kids_doodle/core/content/content_repository.dart';
import 'package:smart_kids_doodle/core/content/pack_assets.dart';
import 'package:smart_kids_doodle/core/content/phrasebook.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/domain/profile_models.dart';
import 'package:smart_kids_doodle/core/progress/profile_repository.dart';
import 'package:smart_kids_doodle/core/progress/progress_providers.dart';
import 'package:smart_kids_doodle/features/activity_picker/activity_items_screen.dart';
import 'package:smart_kids_doodle/features/item_picker/item_providers.dart';
import 'package:smart_kids_doodle/features/meet/meet_screen.dart';

import 'content_repository_test.dart' show DiskPackAssets;

/// The shipped packs plus the test-only packs in `test/fixtures/packs/`
/// (a fake voice language `zz` and a Bengali script pack), served as if
/// they were bundled: a new language or alphabet is assets only (ADR-057).
class FixturePackAssets implements PackAssets {
  static const fixtures = 'test/fixtures/packs/';

  @override
  Future<List<String>> list(String prefix) async => [
    ...await DiskPackAssets().list(prefix),
    for (final f in Directory(fixtures).listSync(recursive: true))
      if (f is File)
        '$packsRoot${f.path.replaceAll(r'\', '/').substring(fixtures.length)}',
  ]..sort();

  @override
  Future<String> loadString(String path) {
    final fixture = File('$fixtures${path.substring(packsRoot.length)}');
    return fixture.existsSync()
        ? fixture.readAsString()
        : File(path).readAsString();
  }
}

class RecordingAudio implements AudioService {
  final said = <(String, String?)>[];

  @override
  Future<void> speak(String text, {String? language}) async =>
      said.add((text, language));

  @override
  Future<void> stop() async {}
}

class NoDbProfiles implements ProfileRepository {
  @override
  Future<void> markUsed(String id, {DateTime? now}) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

ChildProfile kid(ProfileSettings settings) => ChildProfile(
  id: 'p1',
  nickname: 'Mia',
  avatar: 'fox',
  ageBand: AgeBand.kinder,
  createdAt: DateTime.utc(2026),
  settings: settings,
);

void main() {
  late ContentRepository repo;

  setUpAll(() async {
    repo = await ContentRepository.load(FixturePackAssets());
  });

  group('voice language (FR-LOC-01, FR-AUD-03)', () {
    test('installed voices come from voice packs', () {
      expect(
        repo.voicePacks.map((p) => p.locale),
        unorderedEquals(['en', 'zz']),
      );
      expect(repo.voicePack('zz')?.ttsLanguage, 'zz-ZZ');
      expect(repo.voicePack('en')?.name, 'English');
    });

    test('a fake second locale is spoken from its assets alone', () async {
      final audio = RecordingAudio();
      final voice = Voice(audio, () => Phrasebook(repo, 'zz'));

      await voice.line('praise.great_job');
      await voice.line('prompt.hello_child', args: {'name': 'Mia'});
      await voice.card('latin_A');
      await voice.word('red');

      expect(audio.said, [
        ('Zub zub!', 'zz-ZZ'),
        ('Zo Mia! Zick a zame!', 'zz-ZZ'),
        ('Za', 'zz-ZZ'),
        ('zed', 'zz-ZZ'),
      ]);
    });

    test('a string the locale lacks falls back to English, said in '
        'English', () async {
      final audio = RecordingAudio();
      final voice = Voice(audio, () => Phrasebook(repo, 'zz'));

      await voice.line('prompt.time_to_rest');
      await voice.line('activity.play');

      expect(audio.said, [
        ('Time to rest. See you soon!', 'en-US'),
        ('Play', 'en-US'),
      ]);
    });

    test('a string no locale has is silence, never an error', () async {
      final audio = RecordingAudio();
      final voice = Voice(audio, () => Phrasebook(repo, 'zz'));

      await voice.line('prompt.no_such_line');
      expect(audio.said, isEmpty);
      // An unknown locale falls back to English for everything.
      expect(
        Phrasebook(repo, 'xx').line('praise.great_job')?.text,
        'Great job!',
      );
      // Before content loads, lines are silent too.
      expect(Phrasebook(null, 'zz').line('praise.great_job'), isNull);
    });

    test('English has every line the app speaks', () {
      final en = repo.strings('en');
      const fixed = [
        'prompt.lets_play',
        'prompt.hello',
        'prompt.hello_child',
        'prompt.daily_gift',
        'prompt.time_to_rest',
        'prompt.spell',
        'prompt.wardrobe',
        'prompt.wardrobe_locked',
        'prompt.wardrobe_got',
        'prompt.look_at_me',
        'prompt.sound_safari',
        'prompt.sound_safari_found',
        'prompt.activities',
        'prompt.pick_item',
        'prompt.meet',
        'praise.great_job',
      ];
      for (final key in [
        ...fixed,
        for (final s in StepType.values) 'activity.${s.name}',
        for (final g in groupNames.keys) 'group.$g',
      ]) {
        expect(en[key], isNotNull, reason: key);
      }
    });

    test('praise variants: the locale has its own, else English', () {
      final en = Phrasebook(repo, 'en').keysWithPrefix('praise.');
      expect(en, contains('praise.great_job'));
      expect(en.length, greaterThanOrEqualTo(4));
      expect(Phrasebook(repo, 'zz').keysWithPrefix('praise.'), [
        'praise.great_job',
      ]);
      expect(Phrasebook(repo, 'xx').keysWithPrefix('praise.'), en);
      expect(Phrasebook(null, 'en').keysWithPrefix('praise.'), isEmpty);
    });

    test("picture words: the locale's list, else English in English", () {
      final (words, language) = Phrasebook(repo, 'zz').pictureWords('latin_A');
      expect(words.map((w) => w.word), contains('Apple'));
      expect(language, 'en-US');
    });

    test('card names: locale, then English, then the card display', () {
      final zz = Phrasebook(repo, 'zz');
      expect(zz.cardName('animals_cat'), 'Zat');
      expect(zz.cardName('latin_B'), 'B');
      expect(Phrasebook(repo, 'en').cardName('latin_A'), 'A');
    });

    test('spelling a word uses the locale template and names', () {
      final cat = repo.card('words_cat')!;
      expect(spell(Phrasebook(repo, 'en'), cat)?.text, 'C, A, T. Cat!');
      expect(spell(Phrasebook(repo, 'zz'), cat)?.text, 'C, Za, T - Cat');
    });

    test('the voice provider follows the active child without a '
        'restart', () async {
      final audio = RecordingAudio();
      final container = ProviderContainer(
        overrides: [
          packAssetsProvider.overrideWithValue(FixturePackAssets()),
          audioServiceProvider.overrideWithValue(audio),
          profileRepositoryProvider.overrideWithValue(NoDbProfiles()),
        ],
      );
      addTearDown(container.dispose);
      await container.read(contentRepositoryProvider.future);
      final notifier = container.read(activeProfileProvider.notifier);
      await notifier.select(kid(const ProfileSettings()));
      final voice = container.read(voiceProvider);

      await voice.line('praise.great_job');
      notifier.refresh(kid(const ProfileSettings(voiceLocale: 'zz')));
      await voice.line('praise.great_job');

      expect(audio.said, [('Great job!', 'en-US'), ('Zub zub!', 'zz-ZZ')]);
    });
  });

  group('alphabets (FR-LOC-01)', () {
    test('installed alphabets come from script packs', () {
      expect(
        repo.scriptPacks.map((p) => p.script),
        unorderedEquals([ScriptId.latin, ScriptId.bengali]),
      );
    });

    bool shows(List<ScriptId> picked, String id) => AlphabetFilter.forChild(
      repo,
      ProfileSettings(alphabetPacks: picked),
    ).showsCard(repo.card(id)!);

    test('only the picked scripts show; cards without a script always '
        'show', () {
      expect(shows([ScriptId.latin], 'latin_A'), isTrue);
      expect(shows([ScriptId.latin], 'bengali_অ'), isFalse);

      expect(shows([ScriptId.bengali], 'bengali_অ'), isTrue);
      expect(shows([ScriptId.bengali], 'latin_A'), isFalse);
      expect(shows([ScriptId.bengali], 'latin_7'), isFalse);
      // A word spelled with Latin letters goes with them.
      expect(shows([ScriptId.bengali], 'words_cat'), isFalse);
      expect(shows([ScriptId.bengali], 'animals_cat'), isTrue);
      expect(shows([ScriptId.bengali], 'shapes_circle'), isTrue);

      expect(shows([ScriptId.latin, ScriptId.bengali], 'latin_A'), isTrue);
      expect(shows([ScriptId.latin, ScriptId.bengali], 'bengali_অ'), isTrue);
    });

    test('a picked script that is not installed shows everything', () {
      expect(shows([ScriptId.devanagari], 'latin_A'), isTrue);
      expect(shows([ScriptId.devanagari], 'bengali_অ'), isTrue);
    });

    test("home worlds and the picker follow the child's alphabets", () async {
      final container = ProviderContainer(
        overrides: [
          packAssetsProvider.overrideWithValue(FixturePackAssets()),
          profileRepositoryProvider.overrideWithValue(NoDbProfiles()),
        ],
      );
      addTearDown(container.dispose);
      final sub = container.listen(allCardsProvider, (_, _) {});
      addTearDown(sub.close);
      await container.read(contentRepositoryProvider.future);
      final notifier = container.read(activeProfileProvider.notifier);
      await notifier.select(kid(const ProfileSettings()));
      Future<List<String>> ids() async => [
        for (final c in await container.read(allCardsProvider.future)) c.id,
      ];

      expect(
        await ids(),
        allOf(contains('latin_A'), isNot(contains('bengali_অ'))),
      );

      notifier.refresh(
        kid(const ProfileSettings(alphabetPacks: [ScriptId.bengali])),
      );
      final bengali = await ids();
      expect(bengali, containsAll(['bengali_অ', 'animals_cat']));
      expect(bengali, isNot(contains('latin_A')));
      expect(
        await container.read(availableWorldsProvider.future),
        contains(WorldId.abcForest),
      );
    });
  });
}
