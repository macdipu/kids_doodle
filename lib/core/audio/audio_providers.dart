import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:smart_kids_doodle/core/audio/audio_primer.dart';
import 'package:smart_kids_doodle/core/audio/audio_service.dart';
import 'package:smart_kids_doodle/core/audio/audio_unlock.dart';
import 'package:smart_kids_doodle/core/audio/clip_player.dart';
import 'package:smart_kids_doodle/core/audio/just_audio_music_player.dart';
import 'package:smart_kids_doodle/core/audio/music_director.dart';
import 'package:smart_kids_doodle/core/audio/sfx.dart';
import 'package:smart_kids_doodle/core/audio/voice.dart';
import 'package:smart_kids_doodle/core/content/content_providers.dart';
import 'package:smart_kids_doodle/core/content/phrasebook.dart';
import 'package:smart_kids_doodle/core/domain/profile_models.dart';
import 'package:smart_kids_doodle/core/progress/progress_providers.dart';

part 'audio_providers.g.dart';

@Riverpod(keepAlive: true)
AudioService audioService(Ref ref) {
  final service = TtsAudioService(
    // Music ducks while the voice speaks (FR-AUD-02).
    onSpeaking: ({required speaking}) =>
        ref.read(musicDirectorProvider).setSpeaking(speaking: speaking),
  );
  ref.onDispose(service.stop);
  // The parent can turn the voice off per child (FR-PAR-03); read it at each
  // call so the change applies at once.
  return VoiceGate(
    service,
    () => ref.read(activeProfileProvider).value?.settings.voiceOn ?? true,
  );
}

/// What the app says, in the active child's voice language (FR-LOC-01).
/// Content and the child are read at each call, so a new language applies
/// at once. Before content loads, fixed lines are silent.
@Riverpod(keepAlive: true)
Voice voice(Ref ref) => Voice(
  ref.watch(audioServiceProvider),
  () => Phrasebook(
    ref.read(contentRepositoryProvider).value,
    ref.read(activeProfileProvider).value?.settings.voiceLocale ??
        const ProfileSettings().voiceLocale,
  ),
  // Recorded clips play at the child's voice level and duck the music like
  // speech (ADR-063).
  clips: GatedClipPlayer(
    ref.watch(clipPlayerProvider),
    () => voiceLevel(ref.read(activeProfileProvider).value?.settings),
    onPlaying: ({required playing}) =>
        ref.read(musicDirectorProvider).setClipPlaying(playing: playing),
  ),
);

/// The level recorded voice clips play at, 0 to 1 (ADR-063). There is no
/// voice volume setting: text-to-speech plays at the engine's full volume
/// and the parent can only switch the voice on or off (FR-PAR-03), so clips
/// play at full volume while it is on and not at all while it is off. A
/// voice slider would change this one function (and set the TTS volume).
double voiceLevel(ProfileSettings? settings) =>
    (settings ?? const ProfileSettings()).voiceOn ? 1 : 0;

/// Recorded voice clips from the packs (ADR-059, ADR-063): just_audio where
/// the app ships, none on desktop hosts (tests). No clip ships yet, so
/// every caller falls back to text-to-speech. Tests may override it with a
/// fake.
@Riverpod(keepAlive: true)
ClipPlayer clipPlayer(Ref ref) {
  if (!kIsWeb && !Platform.isAndroid && !Platform.isIOS) {
    return const NoClipPlayer();
  }
  final player = JustAudioClipPlayer();
  ref.onDispose(player.dispose);
  return player;
}

/// The music output: just_audio on the platforms the app ships on (Android,
/// iOS, web); silence elsewhere, such as the desktop hosts tests run on,
/// where just_audio has no backend. Tests may override it with a fake.
@Riverpod(keepAlive: true)
MusicPlayer musicPlayer(Ref ref) =>
    kIsWeb || Platform.isAndroid || Platform.isIOS
    ? JustAudioMusicPlayer()
    : const SilentMusicPlayer();

/// Background music (ADR-045). The app feeds it the route; the level follows
/// the active child's setting.
@Riverpod(keepAlive: true)
MusicDirector musicDirector(Ref ref) {
  final director = MusicDirector(
    ref.watch(musicPlayerProvider),
    worldOfCard: (id) =>
        ref.read(contentRepositoryProvider).value?.card(id)?.world,
  );
  ref
    ..listen(
      activeProfileProvider,
      (_, next) => director.setLevel(
        next.value?.settings.musicVolume ?? const ProfileSettings().musicVolume,
      ),
      fireImmediately: true,
    )
    ..onDispose(director.dispose);
  return director;
}

/// The sound-effect output: just_audio where the app ships, silence on
/// desktop hosts (ADR-049). Tests may override it with a fake.
@Riverpod(keepAlive: true)
SfxPlayer sfxPlayer(Ref ref) => kIsWeb || Platform.isAndroid || Platform.isIOS
    ? JustAudioSfxPlayer()
    : const SilentSfxPlayer();

/// Sound effects at the active child's level, read at each play.
@Riverpod(keepAlive: true)
SfxService sfx(Ref ref) => SfxService(
  ref.watch(sfxPlayerProvider),
  () =>
      ref.read(activeProfileProvider).value?.settings.sfxVolume ??
      const ProfileSettings().sfxVolume,
);

/// Unlocks and preloads every audio output on the splash play tap
/// (FR-ONB-01, ADR-054): the voice, the music and the effects. Outputs
/// that cannot be primed (silent ones on desktop hosts, test fakes) are
/// skipped.
@Riverpod(keepAlive: true)
AudioUnlock audioUnlock(Ref ref) => AudioUnlock([
  ...<Object>[
    ref.read(audioServiceProvider),
    ref.read(musicDirectorProvider),
    ref.read(sfxPlayerProvider),
  ].whereType<AudioPrimer>(),
]);
