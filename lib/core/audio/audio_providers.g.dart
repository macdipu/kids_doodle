// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'audio_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(audioService)
final audioServiceProvider = AudioServiceProvider._();

final class AudioServiceProvider
    extends $FunctionalProvider<AudioService, AudioService, AudioService>
    with $Provider<AudioService> {
  AudioServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'audioServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$audioServiceHash();

  @$internal
  @override
  $ProviderElement<AudioService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AudioService create(Ref ref) {
    return audioService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AudioService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AudioService>(value),
    );
  }
}

String _$audioServiceHash() => r'4685973a5ad981343c6099128715a517504184db';

/// What the app says, in the active child's voice language (FR-LOC-01).
/// Content and the child are read at each call, so a new language applies
/// at once. Before content loads, fixed lines are silent.

@ProviderFor(voice)
final voiceProvider = VoiceProvider._();

/// What the app says, in the active child's voice language (FR-LOC-01).
/// Content and the child are read at each call, so a new language applies
/// at once. Before content loads, fixed lines are silent.

final class VoiceProvider extends $FunctionalProvider<Voice, Voice, Voice>
    with $Provider<Voice> {
  /// What the app says, in the active child's voice language (FR-LOC-01).
  /// Content and the child are read at each call, so a new language applies
  /// at once. Before content loads, fixed lines are silent.
  VoiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'voiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$voiceHash();

  @$internal
  @override
  $ProviderElement<Voice> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Voice create(Ref ref) {
    return voice(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Voice value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Voice>(value),
    );
  }
}

String _$voiceHash() => r'591047a3430c2f22c89ebf873835a078ab06b01a';

/// Recorded voice clips from the packs (ADR-059, ADR-063): just_audio where
/// the app ships, none on desktop hosts (tests). No clip ships yet, so
/// every caller falls back to text-to-speech. Tests may override it with a
/// fake.

@ProviderFor(clipPlayer)
final clipPlayerProvider = ClipPlayerProvider._();

/// Recorded voice clips from the packs (ADR-059, ADR-063): just_audio where
/// the app ships, none on desktop hosts (tests). No clip ships yet, so
/// every caller falls back to text-to-speech. Tests may override it with a
/// fake.

final class ClipPlayerProvider
    extends $FunctionalProvider<ClipPlayer, ClipPlayer, ClipPlayer>
    with $Provider<ClipPlayer> {
  /// Recorded voice clips from the packs (ADR-059, ADR-063): just_audio where
  /// the app ships, none on desktop hosts (tests). No clip ships yet, so
  /// every caller falls back to text-to-speech. Tests may override it with a
  /// fake.
  ClipPlayerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'clipPlayerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$clipPlayerHash();

  @$internal
  @override
  $ProviderElement<ClipPlayer> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ClipPlayer create(Ref ref) {
    return clipPlayer(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ClipPlayer value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ClipPlayer>(value),
    );
  }
}

String _$clipPlayerHash() => r'3a9f214061f2778c6b4f00fa25d54df1926f2373';

/// The music output: just_audio on the platforms the app ships on (Android,
/// iOS, web); silence elsewhere, such as the desktop hosts tests run on,
/// where just_audio has no backend. Tests may override it with a fake.

@ProviderFor(musicPlayer)
final musicPlayerProvider = MusicPlayerProvider._();

/// The music output: just_audio on the platforms the app ships on (Android,
/// iOS, web); silence elsewhere, such as the desktop hosts tests run on,
/// where just_audio has no backend. Tests may override it with a fake.

final class MusicPlayerProvider
    extends $FunctionalProvider<MusicPlayer, MusicPlayer, MusicPlayer>
    with $Provider<MusicPlayer> {
  /// The music output: just_audio on the platforms the app ships on (Android,
  /// iOS, web); silence elsewhere, such as the desktop hosts tests run on,
  /// where just_audio has no backend. Tests may override it with a fake.
  MusicPlayerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'musicPlayerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$musicPlayerHash();

  @$internal
  @override
  $ProviderElement<MusicPlayer> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  MusicPlayer create(Ref ref) {
    return musicPlayer(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MusicPlayer value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MusicPlayer>(value),
    );
  }
}

String _$musicPlayerHash() => r'b6a15f146df09c9ff4bd0f8b8b1fff65851162d1';

/// Background music (ADR-045). The app feeds it the route; the level follows
/// the active child's setting.

@ProviderFor(musicDirector)
final musicDirectorProvider = MusicDirectorProvider._();

/// Background music (ADR-045). The app feeds it the route; the level follows
/// the active child's setting.

final class MusicDirectorProvider
    extends $FunctionalProvider<MusicDirector, MusicDirector, MusicDirector>
    with $Provider<MusicDirector> {
  /// Background music (ADR-045). The app feeds it the route; the level follows
  /// the active child's setting.
  MusicDirectorProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'musicDirectorProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$musicDirectorHash();

  @$internal
  @override
  $ProviderElement<MusicDirector> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  MusicDirector create(Ref ref) {
    return musicDirector(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MusicDirector value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MusicDirector>(value),
    );
  }
}

String _$musicDirectorHash() => r'c43f38a0b3011e313ade7d9e2f297d04f7362c5c';

/// The sound-effect output: just_audio where the app ships, silence on
/// desktop hosts (ADR-049). Tests may override it with a fake.

@ProviderFor(sfxPlayer)
final sfxPlayerProvider = SfxPlayerProvider._();

/// The sound-effect output: just_audio where the app ships, silence on
/// desktop hosts (ADR-049). Tests may override it with a fake.

final class SfxPlayerProvider
    extends $FunctionalProvider<SfxPlayer, SfxPlayer, SfxPlayer>
    with $Provider<SfxPlayer> {
  /// The sound-effect output: just_audio where the app ships, silence on
  /// desktop hosts (ADR-049). Tests may override it with a fake.
  SfxPlayerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sfxPlayerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sfxPlayerHash();

  @$internal
  @override
  $ProviderElement<SfxPlayer> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SfxPlayer create(Ref ref) {
    return sfxPlayer(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SfxPlayer value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SfxPlayer>(value),
    );
  }
}

String _$sfxPlayerHash() => r'3f0d6d41211edc767f4ba2ad6f99c9389b539041';

/// Sound effects at the active child's level, read at each play.

@ProviderFor(sfx)
final sfxProvider = SfxProvider._();

/// Sound effects at the active child's level, read at each play.

final class SfxProvider
    extends $FunctionalProvider<SfxService, SfxService, SfxService>
    with $Provider<SfxService> {
  /// Sound effects at the active child's level, read at each play.
  SfxProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sfxProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sfxHash();

  @$internal
  @override
  $ProviderElement<SfxService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SfxService create(Ref ref) {
    return sfx(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SfxService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SfxService>(value),
    );
  }
}

String _$sfxHash() => r'71f994a3c9a2b18ab9bd131831134ebf1e21be84';

/// Unlocks and preloads every audio output on the splash play tap
/// (FR-ONB-01, ADR-054): the voice, the music and the effects. Outputs
/// that cannot be primed (silent ones on desktop hosts, test fakes) are
/// skipped.

@ProviderFor(audioUnlock)
final audioUnlockProvider = AudioUnlockProvider._();

/// Unlocks and preloads every audio output on the splash play tap
/// (FR-ONB-01, ADR-054): the voice, the music and the effects. Outputs
/// that cannot be primed (silent ones on desktop hosts, test fakes) are
/// skipped.

final class AudioUnlockProvider
    extends $FunctionalProvider<AudioUnlock, AudioUnlock, AudioUnlock>
    with $Provider<AudioUnlock> {
  /// Unlocks and preloads every audio output on the splash play tap
  /// (FR-ONB-01, ADR-054): the voice, the music and the effects. Outputs
  /// that cannot be primed (silent ones on desktop hosts, test fakes) are
  /// skipped.
  AudioUnlockProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'audioUnlockProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$audioUnlockHash();

  @$internal
  @override
  $ProviderElement<AudioUnlock> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AudioUnlock create(Ref ref) {
    return audioUnlock(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AudioUnlock value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AudioUnlock>(value),
    );
  }
}

String _$audioUnlockHash() => r'5e2b79222711ee06f8ed15497b556fe0ade91840';
