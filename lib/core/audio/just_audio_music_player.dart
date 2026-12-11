import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:smart_kids_doodle/core/audio/music_director.dart';

/// [MusicPlayer] over just_audio, looping bundled assets. The player is made
/// on first use, so screens that never play music never start it.
class JustAudioMusicPlayer implements MusicPlayer, MusicPreloader {
  /// The longest a `play` waits for a preload still running.
  static const preloadWait = Duration(seconds: 2);

  AudioPlayer? _player;

  /// The asset the player holds now, so playing it again skips the load.
  String? _loaded;

  Future<void>? _preloading;

  @override
  Future<void> preload(String track) => _preloading ??= _preload(track);

  Future<void> _preload(String track) async {
    try {
      final p = _player ??= AudioPlayer();
      final load = p.setAsset(track);
      if (kIsWeb) {
        // Browsers allow audio only after a gesture: start the element now,
        // while the tap still counts, silent, and pause once loaded.
        unawaited(p.setVolume(0).catchError((Object _) {}));
        unawaited(p.play().catchError((Object e) => debugPrint('Music: $e')));
      }
      await load;
      _loaded = track;
      if (kIsWeb) await p.pause();
    } on Object catch (e) {
      _loaded = null;
      debugPrint('Music preload failed (ignored): $e');
    }
  }

  @override
  Future<void> play(String track, double volume) async {
    try {
      final preloading = _preloading;
      if (preloading != null) {
        await preloading.timeout(preloadWait, onTimeout: () {});
      }
      final p = _player ??= AudioPlayer();
      await p.setLoopMode(LoopMode.one);
      await p.setVolume(volume);
      if (_loaded != track) {
        _loaded = null;
        await p.setAsset(track);
        _loaded = track;
      } else {
        await p.seek(Duration.zero);
      }
      // play() completes only when playback ends, which a loop never does.
      unawaited(
        p.play().catchError((Object e) => debugPrint('Music failed: $e')),
      );
    } on Object catch (e) {
      debugPrint('Music failed (ignored): $e');
    }
  }

  @override
  Future<void> setVolume(double volume) async {
    try {
      await _player?.setVolume(volume);
    } on Object catch (e) {
      debugPrint('Music volume failed (ignored): $e');
    }
  }

  @override
  Future<void> stop() async {
    // A stopped player may drop its source; load it again next time.
    _loaded = null;
    try {
      await _player?.stop();
    } on Object catch (e) {
      debugPrint('Music stop failed (ignored): $e');
    }
  }
}
