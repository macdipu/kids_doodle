import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';

/// Plays recorded voice clips that ship inside content packs: a card's
/// recorded name (`names`), a letter's phonic or an animal's call
/// (`sounds`) (ADR-059, ADR-063). No clips ship yet: voice is
/// text-to-speech (ADR-011), so callers fall back to it when [play]
/// returns false, and a recording dropped into a pack is used with no code
/// change.
abstract class ClipPlayer {
  /// Plays the clip at [path], relative to a pack folder
  /// (`audio/letters/b_sound.m4a`, as cards give it), at [volume] (0 to 1).
  /// Returns whether a clip was found and started; false when there is none
  /// or it failed. [onDone] runs once when a started clip ends, is cut short
  /// by the next one or fails while playing; never for a clip that did not
  /// start. Never throws.
  Future<bool> play(String path, {double volume = 1, VoidCallback? onDone});

  /// Whether a clip at [path] ships: true or false once known, null while
  /// the player cannot tell yet without waiting. Lets the voice speak at
  /// once, in order, when there is surely no clip.
  bool? has(String path);
}

/// Finds no clips: for platforms without an audio backend (the desktop
/// hosts tests run on) and before any recording ships.
class NoClipPlayer implements ClipPlayer {
  const NoClipPlayer();

  @override
  Future<bool> play(
    String path, {
    double volume = 1,
    VoidCallback? onDone,
  }) async => false;

  @override
  bool? has(String path) => false;
}

/// The active child's voice for clips: plays at [level] (0 to 1, read at
/// each play; 0 is the voice switched off, which finds no clip, as
/// `VoiceGate` silences speech) and reports through [onPlaying] while any
/// clip plays, so music ducks under it as under speech (FR-AUD-02,
/// ADR-063).
class GatedClipPlayer implements ClipPlayer {
  GatedClipPlayer(this._inner, this.level, {this.onPlaying});

  final ClipPlayer _inner;
  final double Function() level;
  final void Function({required bool playing})? onPlaying;

  /// Clips started and not yet done (more than one only for a moment, when
  /// a new clip cuts the last one short).
  var _active = 0;

  void _count(int by) {
    final was = _active > 0;
    _active += by;
    final now = _active > 0;
    if (was != now) onPlaying?.call(playing: now);
  }

  @override
  bool? has(String path) => level() <= 0 ? false : _inner.has(path);

  @override
  Future<bool> play(
    String path, {
    double volume = 1,
    VoidCallback? onDone,
  }) async {
    final v = (volume * level()).clamp(0.0, 1.0);
    if (v <= 0) return false;
    var ended = false;
    var counted = false;
    final ok = await _inner.play(
      path,
      volume: v,
      onDone: () {
        if (ended) return;
        ended = true;
        if (counted) _count(-1);
        onDone?.call();
      },
    );
    // A clip that ended before play returned is not counted at all.
    if (ok && !ended) {
      counted = true;
      _count(1);
    }
    return ok;
  }
}

/// [ClipPlayer] over just_audio. A clip is looked up in the asset manifest
/// under any pack (`assets/packs/<pack>/<path>`), so a missing recording
/// costs no failed load. One player, so a new clip cuts the last one short.
class JustAudioClipPlayer implements ClipPlayer {
  /// Starts reading the asset manifest at once, so [has] knows by the time
  /// a child first hears anything.
  JustAudioClipPlayer({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle {
    unawaited(_assets);
  }

  static const packsRoot = 'assets/packs/';

  final AssetBundle _bundle;
  late final Future<Map<String, String>> _assets = _loadAssets();

  /// Pack-relative path to asset, once the manifest is read.
  Map<String, String>? _known;
  AudioPlayer? _player;
  StreamSubscription<PlayerState>? _state;

  /// What to call when the clip playing now is done.
  VoidCallback? _done;

  /// [asset]'s path inside its pack folder, or null outside the packs.
  @visibleForTesting
  static String? packPath(String asset) {
    if (!asset.startsWith(packsRoot)) return null;
    final slash = asset.indexOf('/', packsRoot.length);
    return slash < 0 ? null : asset.substring(slash + 1);
  }

  Future<Map<String, String>> _loadAssets() async {
    var found = <String, String>{};
    try {
      final manifest = await AssetManifest.loadFromAssetBundle(_bundle);
      found = {for (final a in manifest.listAssets()) ?packPath(a): a};
    } on Object catch (e) {
      debugPrint('Clip manifest failed (ignored): $e');
    }
    return _known = found;
  }

  @override
  bool? has(String path) => _known?.containsKey(path);

  /// Stops listening and frees the player.
  Future<void> dispose() async {
    _finish();
    try {
      await _state?.cancel();
      await _player?.dispose();
    } on Object catch (e) {
      debugPrint('Clip dispose failed (ignored): $e');
    }
  }

  void _finish() {
    final done = _done;
    _done = null;
    done?.call();
  }

  @override
  Future<bool> play(
    String path, {
    double volume = 1,
    VoidCallback? onDone,
  }) async {
    try {
      final asset = (await _assets)[path];
      if (asset == null) return false;
      final p = _player ??= AudioPlayer();
      _state ??= p.playerStateStream.listen(
        (s) {
          if (s.processingState == ProcessingState.completed) _finish();
        },
        onError: (Object e) {
          debugPrint('Clip: $e');
          _finish();
        },
      );
      // The last clip is cut short.
      await p.stop();
      _finish();
      await p.setAsset(asset);
      await p.setVolume(volume);
      // Two plays started together: the one that loaded first is done now.
      _finish();
      _done = onDone;
      // play() completes when the clip ends; nothing waits for that.
      unawaited(
        p.play().catchError((Object e) {
          debugPrint('Clip: $e');
          _finish();
        }),
      );
      return true;
    } on Object catch (e) {
      debugPrint('Clip failed (ignored): $e');
      return false;
    }
  }
}
