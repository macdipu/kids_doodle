import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_kids_doodle/core/audio/audio_providers.dart';
import 'package:smart_kids_doodle/core/audio/clip_player.dart';
import 'package:smart_kids_doodle/core/audio/music_director.dart';
import 'package:smart_kids_doodle/core/audio/voice.dart';
import 'package:smart_kids_doodle/core/content/content_repository.dart';
import 'package:smart_kids_doodle/core/content/phrasebook.dart';
import 'package:smart_kids_doodle/core/domain/profile_models.dart';

import '../../features/child_flow/child_flow_test.dart' show FakeAudio;
import '../content/content_repository_test.dart' show DiskPackAssets;
import '../content/locale_packs_test.dart' show FixturePackAssets;
import 'music_director_test.dart' show FakeMusic;

/// Finds the clips in [have] and records every clip asked for. A started
/// clip plays until [finish] (or a later clip cuts it short).
class FakeClips implements ClipPlayer {
  FakeClips([this.have = const {}]);

  final Set<String> have;
  final asked = <String>[];
  final played = <String>[];
  final volumes = <double>[];
  VoidCallback? _done;

  @override
  bool? has(String path) => have.contains(path);

  @override
  Future<bool> play(
    String path, {
    double volume = 1,
    VoidCallback? onDone,
  }) async {
    asked.add(path);
    if (!have.contains(path)) return false;
    finish(); // The last clip is cut short.
    played.add(path);
    volumes.add(volume);
    _done = onDone;
    return true;
  }

  /// The clip playing now ends.
  void finish() {
    final done = _done;
    _done = null;
    done?.call();
  }
}

/// Speech that ducks [music] the way `TtsAudioService` does: down on
/// speak, back up when stopped.
class DuckingAudio extends FakeAudio {
  DuckingAudio(this.music);

  final MusicDirector music;

  @override
  Future<void> speak(String text, {String? language}) async {
    music.setSpeaking(speaking: true);
    await super.speak(text, language: language);
  }

  @override
  Future<void> stop() async => music.setSpeaking(speaking: false);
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
    expect(const NoClipPlayer().has('audio/x.m4a'), isFalse);
    expect(await const NoClipPlayer().play('audio/x.m4a'), isFalse);
  });

  group('the voice level', () {
    test('a gated player finds no clip while the voice is off', () async {
      final inner = FakeClips({'a.m4a'});
      var level = 0.0;
      final gated = GatedClipPlayer(inner, () => level);
      expect(gated.has('a.m4a'), isFalse);
      expect(await gated.play('a.m4a'), isFalse);
      expect(inner.asked, isEmpty);
      level = 1;
      expect(gated.has('a.m4a'), isTrue);
      expect(await gated.play('a.m4a'), isTrue);
    });

    test('clips play at the level, read at each play', () async {
      final inner = FakeClips({'a.m4a'});
      var level = 1.0;
      final gated = GatedClipPlayer(inner, () => level);
      await gated.play('a.m4a');
      level = 0.5;
      await gated.play('a.m4a', volume: 0.8);
      expect(inner.volumes, [1.0, 0.4]);
    });

    test("follows the child's voice switch", () {
      expect(voiceLevel(null), 1);
      expect(voiceLevel(const ProfileSettings()), 1);
      expect(voiceLevel(const ProfileSettings(voiceOn: false)), 0);
    });
  });

  group('ducking', () {
    late FakeMusic music;
    late MusicDirector director;
    late FakeClips inner;
    late GatedClipPlayer gated;

    setUp(() {
      music = FakeMusic();
      director = MusicDirector(music)..setLocation('/home');
      inner = FakeClips({'a.m4a', 'b.m4a'});
      gated = GatedClipPlayer(
        inner,
        () => 1,
        onPlaying: ({required playing}) =>
            director.setClipPlaying(playing: playing),
      );
    });

    double full() => 0.6 * MusicDirector.baseVolume;
    double ducked() => full() * MusicDirector.duck;

    test(
      'music drops to 20% while a clip plays and comes back after',
      () async {
        expect(music.volume, closeTo(full(), 1e-9));
        await gated.play('a.m4a');
        expect(music.volume, closeTo(ducked(), 1e-9));
        inner.finish();
        expect(music.volume, closeTo(full(), 1e-9));
      },
    );

    test('a missing clip does not duck', () async {
      expect(await gated.play('missing.m4a'), isFalse);
      expect(music.volume, closeTo(full(), 1e-9));
    });

    test('a clip cut short by the next one keeps the music down', () async {
      await gated.play('a.m4a');
      await gated.play('b.m4a');
      expect(music.volume, closeTo(ducked(), 1e-9));
      inner.finish();
      expect(music.volume, closeTo(full(), 1e-9));
    });

    test('speech stopped for a clip does not bring the music back', () async {
      director.setSpeaking(speaking: true);
      await gated.play('a.m4a');
      director.setSpeaking(speaking: false);
      expect(music.volume, closeTo(ducked(), 1e-9));
      inner.finish();
      expect(music.volume, closeTo(full(), 1e-9));
    });

    test('a clip that ends before play returns is not counted', () async {
      final quick = _QuickClips();
      var ducking = false;
      final g = GatedClipPlayer(
        quick,
        () => 1,
        onPlaying: ({required playing}) => ducking = playing,
      );
      expect(await g.play('a.m4a'), isTrue);
      expect(ducking, isFalse);
    });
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

  group('a card name', () {
    late ContentRepository repo;
    setUpAll(() async {
      repo = await ContentRepository.load(DiskPackAssets());
    });

    test('is its recorded names clip when it ships (a colour)', () async {
      final audio = FakeAudio();
      final clips = FakeClips({'audio/colors/red.m4a'});
      final voice = Voice(audio, () => Phrasebook(repo, 'en'), clips: clips);
      await voice.card('colors_red');
      expect(clips.played, ['audio/colors/red.m4a']);
      expect(audio.spoken, isEmpty);
    });

    test('is spoken at once, in order, when no clip ships', () {
      final audio = FakeAudio();
      final voice = Voice(
        audio,
        () => Phrasebook(repo, 'en'),
        clips: FakeClips(),
      );
      // Not awaited: the name must start before the next line does.
      unawaited(voice.card('colors_red'));
      unawaited(voice.word('blue'));
      expect(audio.spoken, ['Red', 'blue']);
    });

    test('a clip cuts speech, and the music stays down under it', () async {
      final music = FakeMusic();
      final director = MusicDirector(music)..setLocation('/home');
      final inner = FakeClips({'audio/animals/cat.m4a'});
      final voice = Voice(
        DuckingAudio(director),
        () => Phrasebook(repo, 'en'),
        clips: GatedClipPlayer(
          inner,
          () => 1,
          onPlaying: ({required playing}) =>
              director.setClipPlaying(playing: playing),
        ),
      );
      await voice.word('Look!');
      await voice.card('animals_cat');
      const ducked = 0.6 * MusicDirector.baseVolume * MusicDirector.duck;
      expect(music.volume, closeTo(ducked, 1e-9));
      inner.finish();
      expect(music.volume, closeTo(0.6 * MusicDirector.baseVolume, 1e-9));
    });

    test("uses the child's locale clip, else English only when the name "
        'would be English anyway', () async {
      final fixtures = await ContentRepository.load(FixturePackAssets());
      // zz has its own name for the cat, so the English recording is not
      // used; it has none for the dog, so the English one is.
      final zz = Phrasebook(fixtures, 'zz');
      expect(zz.nameClip('animals_cat'), isNull);
      expect(zz.nameClip('animals_dog'), 'audio/animals/dog.m4a');
      expect(
        Phrasebook(fixtures, 'en').nameClip('animals_cat'),
        'audio/animals/cat.m4a',
      );
    });
  });
}

/// A clip so short it ends inside `play`.
class _QuickClips implements ClipPlayer {
  @override
  bool? has(String path) => true;

  @override
  Future<bool> play(
    String path, {
    double volume = 1,
    VoidCallback? onDone,
  }) async {
    onDone?.call();
    return true;
  }
}
