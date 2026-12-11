import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

/// The sound-effect library (UX_GUIDELINES, ADR-049).
enum Sfx {
  /// A bubble or balloon bursts.
  pop,

  /// Something right that is not a drop: a match, a right picture.
  sparkle,

  /// Not right: a gentle spring, never a buzzer.
  boing,

  /// A piece clicks into place.
  snap,

  /// An activity is finished.
  cheer,

  /// A small tap, such as joining a dot.
  click;

  String get asset => 'assets/sfx/$name.wav';
}

/// Plays short effects over music and voice. Never throws.
abstract class SfxPlayer {
  Future<void> play(Sfx sfx, double volume);
}

/// Plays nothing: for platforms without an audio backend (the desktop
/// hosts tests run on).
class SilentSfxPlayer implements SfxPlayer {
  const SilentSfxPlayer();

  @override
  Future<void> play(Sfx sfx, double volume) async {}
}

/// [SfxPlayer] over just_audio: one player per effect, loaded on first use
/// and rewound for each play, so a quick second pop cuts the first short
/// rather than piling up players.
class JustAudioSfxPlayer implements SfxPlayer {
  final _players = <Sfx, AudioPlayer>{};

  @override
  Future<void> play(Sfx sfx, double volume) async {
    try {
      var p = _players[sfx];
      if (p == null) {
        p = _players[sfx] = AudioPlayer();
        await p.setAsset(sfx.asset);
      }
      await p.setVolume(volume);
      await p.seek(Duration.zero);
      // play() completes when the sound ends; nothing waits for that.
      unawaited(p.play().catchError((Object e) => debugPrint('Sfx: $e')));
    } on Object catch (e) {
      debugPrint('Sfx failed (ignored): $e');
    }
  }
}

/// Plays effects at the active child's level (`sfxVolume`, 0 is off).
class SfxService {
  SfxService(this._player, this._level);

  /// Effects sit under the voice: the child's level is scaled by this.
  static const baseVolume = 0.6;

  final SfxPlayer _player;
  final double Function() _level;

  void play(Sfx sfx) {
    final level = _level();
    if (level <= 0) return;
    unawaited(_player.play(sfx, level * baseVolume));
  }
}
