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
