import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/audio/audio_service.dart';
import 'package:smart_kids_doodle/core/content/content_providers.dart';
import 'package:smart_kids_doodle/core/content/content_repository.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/domain/profile_models.dart';
import 'package:smart_kids_doodle/core/progress/profile_repository.dart';
import 'package:smart_kids_doodle/core/progress/progress_providers.dart';
import 'package:smart_kids_doodle/features/parent_zone/child_settings_screen.dart';

import '../../core/content/locale_packs_test.dart' show FixturePackAssets;

class RecordingRepo implements ProfileRepository {
  final settings = <ProfileSettings>[];
  final bands = <AgeBand>[];

  @override
  Future<void> updateSettings(String id, ProfileSettings s) async =>
      settings.add(s);

  @override
  Future<void> updateAgeBand(String id, AgeBand band) async => bands.add(band);

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

class CountingAudio implements AudioService {
  int spoken = 0;

  @override
  Future<void> speak(String text, {String? language}) async => spoken++;

  @override
  Future<void> stop() async {}
}

void main() {
  final kid = ChildProfile(
    id: 'p1',
    nickname: 'Mia',
    avatar: 'fox',
    ageBand: AgeBand.preK,
    createdAt: DateTime.utc(2026),
  );

  testWidgets('every setting saves through the repository', (tester) async {
    tester.view.physicalSize = const Size(900, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repo = RecordingRepo();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          profilesProvider.overrideWith((ref) => Stream.value([kid])),
          profileRepositoryProvider.overrideWithValue(repo),
        ],
        child: const MaterialApp(home: ChildSettingsScreen(profileId: 'p1')),
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(find.text('Mia'), findsOneWidget);

    await tester.tap(find.byKey(const Key('setting_voice')));
    await tester.pump();
    expect(repo.settings.last.voiceOn, isFalse);

    Slider slider(String key) => tester.widget<Slider>(
      find.descendant(of: find.byKey(Key(key)), matching: find.byType(Slider)),
    );
    await tester.ensureVisible(find.byKey(const Key('setting_music')));
    expect(slider('setting_music').value, 0.6);
    slider('setting_music').onChanged!(0);
    await tester.pump();
    expect(repo.settings.last.musicVolume, 0);
    // A drag that stays on the same step writes nothing.
    final writes = repo.settings.length;
    slider('setting_music').onChanged!(0.6);
    expect(repo.settings.length, writes);

    await tester.ensureVisible(find.byKey(const Key('setting_sfx')));
    slider('setting_sfx').onChanged!(0.4);
    await tester.pump();
    expect(repo.settings.last.sfxVolume, 0.4);

    await tester.ensureVisible(find.byKey(const Key('setting_left_handed')));
    await tester.tap(find.byKey(const Key('setting_left_handed')));
    await tester.pump();
    expect(repo.settings.last.leftHanded, isTrue);

    await tester.ensureVisible(find.byKey(const Key('setting_reduce_motion')));
    await tester.tap(find.byKey(const Key('setting_reduce_motion')));
    await tester.pump();
    expect(repo.settings.last.reduceMotion, isTrue);

    await tester.ensureVisible(find.byKey(const Key('setting_ink_glitter')));
    await tester.tap(find.byKey(const Key('setting_ink_glitter')));
    await tester.pump();
    expect(repo.settings.last.traceBrush, BrushType.glitter);

    await tester.ensureVisible(find.byKey(const Key('setting_unlock_all')));
    await tester.tap(find.byKey(const Key('setting_unlock_all')));
    await tester.pump();
    expect(repo.settings.last.unlockAll, isTrue);

    await tester.ensureVisible(find.text('30 min'));
    await tester.tap(find.text('30 min'));
    await tester.pump();
    expect(repo.settings.last.dailyLimitMin, 30);

    await tester.ensureVisible(find.text('4-6'));
    await tester.tap(find.text('4-6'));
    await tester.pump();
    expect(repo.bands, [AgeBand.kinder]);
  });

  testWidgets('voice language and alphabets list only installed packs '
      '(FR-LOC-01)', (tester) async {
    tester.view.physicalSize = const Size(900, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final content = (await tester.runAsync(
      () => ContentRepository.load(FixturePackAssets()),
    ))!;
    final repo = RecordingRepo();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          profilesProvider.overrideWith((ref) => Stream.value([kid])),
          profileRepositoryProvider.overrideWithValue(repo),
          contentRepositoryProvider.overrideWith((ref) => content),
        ],
        child: const MaterialApp(home: ChildSettingsScreen(profileId: 'p1')),
      ),
    );
    await tester.pump();
    await tester.pump();

    // English and the test language; Latin and the test alphabet.
    expect(find.text('English'), findsOneWidget);
    expect(find.text('Zedish (test)'), findsOneWidget);
    expect(find.text('Latin (A-Z)'), findsOneWidget);
    expect(find.text('Bengali (test)'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('setting_locale_zz')));
    await tester.tap(find.byKey(const Key('setting_locale_zz')));
    await tester.pump();
    expect(repo.settings.last.voiceLocale, 'zz');

    await tester.ensureVisible(find.byKey(const Key('setting_script_bengali')));
    await tester.tap(find.byKey(const Key('setting_script_bengali')));
    await tester.pump();
    expect(repo.settings.last.alphabetPacks, [
      ScriptId.latin,
      ScriptId.bengali,
    ]);

    // Turning off the only alphabet is refused: a child always has letters.
    final writes = repo.settings.length;
    await tester.tap(find.byKey(const Key('setting_script_latin')));
    await tester.pump();
    expect(repo.settings.length, writes);
  });

  test('VoiceGate mutes speech while the voice setting is off', () async {
    final inner = CountingAudio();
    var on = true;
    final gate = VoiceGate(inner, () => on);
    await gate.speak('A');
    on = false;
    await gate.speak('B');
    expect(inner.spoken, 1);
  });
}
