import 'package:flutter_test/flutter_test.dart';
import 'package:smart_kids_doodle/core/audio/clip_player.dart';
import 'package:smart_kids_doodle/core/audio/voice.dart';
import 'package:smart_kids_doodle/core/content/content_repository.dart';
import 'package:smart_kids_doodle/core/content/phrasebook.dart';

import '../../features/child_flow/child_flow_test.dart' show FakeAudio;
import '../content/content_repository_test.dart' show DiskPackAssets;

/// Finds the clips in [have] and records every clip asked for.
class FakeClips implements ClipPlayer {
  FakeClips([this.have = const {}]);

  final Set<String> have;
  final asked = <String>[];
  final played = <String>[];

  @override
  Future<bool> play(String path) async {
    asked.add(path);
    if (!have.contains(path)) return false;
    played.add(path);
    return true;
  }
}

void main() {
  test('a pack asset path is the path inside its pack folder', () {
    expect(
      JustAudioClipPlayer.packPath(
        'assets/packs/script_latin/audio/letters/b_sound.m4a',
      ),
      'audio/letters/b_sound.m4a',
    );
    expect(JustAudioClipPlayer.packPath('assets/sfx/pop.wav'), isNull);
    expect(JustAudioClipPlayer.packPath('assets/packs/pack.json'), isNull);
  });

  test('no clip player finds nothing', () async {
    expect(await const NoClipPlayer().play('audio/x.m4a'), isFalse);
  });

  test('a gated player finds no clip while the voice is off', () async {
    final inner = FakeClips({'a.m4a'});
    var on = false;
    final gated = GatedClipPlayer(inner, () => on);
    expect(await gated.play('a.m4a'), isFalse);
    expect(inner.asked, isEmpty);
    on = true;
    expect(await gated.play('a.m4a'), isTrue);
  });

  group('a card sound', () {
    late ContentRepository repo;
    setUpAll(() async {
      repo = await ContentRepository.load(DiskPackAssets());
    });

    test("is the card's sounds clip when it ships", () async {
      final audio = FakeAudio();
      final clips = FakeClips({'audio/letters/b_sound.m4a'});
      final voice = Voice(audio, () => Phrasebook(repo, 'en'), clips: clips);
      await voice.cardSound(
        'latin_B',
        fallback: voice.book.line('prompt.sound_safari', args: {'letter': 'B'}),
      );
      expect(clips.played, ['audio/letters/b_sound.m4a']);
      expect(audio.spoken, isEmpty);
    });

    test('falls back to speech when no clip ships', () async {
      final audio = FakeAudio();
      final clips = FakeClips();
      final voice = Voice(audio, () => Phrasebook(repo, 'en'), clips: clips);
      await voice.cardSound(
        'latin_B',
        fallback: voice.book.line('prompt.sound_safari', args: {'letter': 'B'}),
      );
      expect(clips.asked, ['audio/letters/b_sound.m4a']);
      expect(audio.spoken, ['B! Which one starts with B?']);
    });

    test('a card without sounds asks for no clip', () async {
      final audio = FakeAudio();
      final clips = FakeClips();
      final voice = Voice(audio, () => Phrasebook(repo, 'en'), clips: clips);
      expect(voice.book.soundClip('animals_cat'), isNull);
      await voice.cardSound('animals_cat', fallback: voice.book.card('x'));
      expect(clips.asked, isEmpty);
      expect(audio.spoken, isEmpty);
    });
  });
}
