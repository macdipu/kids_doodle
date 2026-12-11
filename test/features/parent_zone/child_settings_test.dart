import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/audio/audio_service.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/domain/profile_models.dart';
import 'package:smart_kids_doodle/core/progress/profile_repository.dart';
import 'package:smart_kids_doodle/core/progress/progress_providers.dart';
import 'package:smart_kids_doodle/features/parent_zone/child_settings_screen.dart';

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
  Future<void> speak(String text) async => spoken++;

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

  testWidgets('toggles and age save through the repository', (tester) async {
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

    await tester.ensureVisible(find.byKey(const Key('setting_music')));
    await tester.tap(find.byKey(const Key('setting_music')));
    await tester.pump();
    expect(repo.settings.last.musicVolume, 0);

    await tester.ensureVisible(find.byKey(const Key('setting_sfx')));
    await tester.tap(find.byKey(const Key('setting_sfx')));
    await tester.pump();
    expect(repo.settings.last.sfxVolume, 0);

    await tester.tap(find.byKey(const Key('setting_unlock_all')));
    await tester.pump();
    expect(repo.settings.last.unlockAll, isTrue);

    await tester.tap(find.text('30 min'));
    await tester.pump();
    expect(repo.settings.last.dailyLimitMin, 30);

    await tester.tap(find.text('4-6'));
    await tester.pump();
    expect(repo.bands, [AgeBand.kinder]);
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
