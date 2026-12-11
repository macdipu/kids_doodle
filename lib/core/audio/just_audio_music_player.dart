import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:smart_kids_doodle/core/audio/music_director.dart';

/// [MusicPlayer] over just_audio, looping bundled assets. The player is made
/// on first use, so screens that never play music never start it.
class JustAudioMusicPlayer implements MusicPlayer {
  AudioPlayer? _player;

  @override
  Future<void> play(String track, double volume) async {
    try {
      final p = _player ??= AudioPlayer();
      await p.setLoopMode(LoopMode.one);
      await p.setVolume(volume);
      await p.setAsset(track);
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
    try {
      await _player?.stop();
    } on Object catch (e) {
      debugPrint('Music stop failed (ignored): $e');
    }
  }
}
