import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:smart_kids_doodle/core/audio/audio_primer.dart';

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
  click,

  /// Tracing: the touch began on a stroke that is not next (FR-TRC-07).
  nudge,

  /// Tracing: the finger slid off the path (FR-TRC-07). Soft and short.
  drift;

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
/// (or all at once by [prime], on the first tap) and rewound for each play,
/// so a quick second pop cuts the first short rather than piling up players.
class JustAudioSfxPlayer implements SfxPlayer, AudioPrimer {
  /// Each effect's player once its asset is loaded; null if loading failed.
  final _players = <Sfx, Future<AudioPlayer?>>{};

  /// Loads every effect; on the web also unlocks each player while the tap
  /// still counts (FR-ONB-01, ADR-054).
  @override
  Future<void> prime() async {
    await Future.wait([
      for (final sfx in Sfx.values) _load(sfx, unlock: kIsWeb),
    ]);
  }

  Future<AudioPlayer?> _load(Sfx sfx, {bool unlock = false}) =>
      _players[sfx] ??= _open(sfx, unlock: unlock);

  Future<AudioPlayer?> _open(Sfx sfx, {required bool unlock}) async {
    final p = AudioPlayer();
    try {
      final load = p.setAsset(sfx.asset);
      if (unlock) {
        // Start the element silently now and pause once loaded.
        unawaited(p.setVolume(0).catchError((Object _) {}));
        unawaited(p.play().catchError((Object e) => debugPrint('Sfx: $e')));
      }
      await load;
      if (unlock) await p.pause();
      return p;
    } on Object catch (e) {
      debugPrint('Sfx load failed (ignored): $e');
      // Try again on the next play.
      unawaited(_players.remove(sfx));
      unawaited(p.dispose().catchError((Object _) {}));
      return null;
    }
  }

  @override
  Future<void> play(Sfx sfx, double volume) async {
    try {
      final p = await _load(sfx);
      if (p == null) return;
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
