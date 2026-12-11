import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';

/// Plays recorded voice clips that ship inside content packs, such as a
/// letter's sound (a card's `sounds`, ADR-059). No clips ship yet: voice is
/// text-to-speech (ADR-011), so callers fall back to it when [play]
/// returns false, and a recording dropped into a pack is used with no code
/// change.
abstract class ClipPlayer {
  /// Plays the clip at [path], relative to a pack folder
  /// (`audio/letters/b_sound.m4a`, as cards give it). Returns whether a
  /// clip was found and started; false when there is none or it failed.
  /// Never throws.
  Future<bool> play(String path);
}

/// Finds no clips: for platforms without an audio backend (the desktop
/// hosts tests run on) and before any recording ships.
class NoClipPlayer implements ClipPlayer {
  const NoClipPlayer();

  @override
  Future<bool> play(String path) async => false;
}

/// Plays only while [isOn] says so (the active child's "voice" setting);
/// off, it finds no clip, and the text-to-speech fallback is silenced by
/// `VoiceGate` in the same way.
class GatedClipPlayer implements ClipPlayer {
  GatedClipPlayer(this._inner, this.isOn);

  final ClipPlayer _inner;
  final bool Function() isOn;

  @override
  Future<bool> play(String path) async => isOn() && await _inner.play(path);
}

/// [ClipPlayer] over just_audio. A clip is looked up in the asset manifest
/// under any pack (`assets/packs/<pack>/<path>`), so a missing recording
/// costs no failed load. One player, so a new clip cuts the last one short.
class JustAudioClipPlayer implements ClipPlayer {
  JustAudioClipPlayer({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  static const packsRoot = 'assets/packs/';

  final AssetBundle _bundle;
  Future<List<String>>? _assets;
  AudioPlayer? _player;

  /// [asset]'s path inside its pack folder, or null outside the packs.
  @visibleForTesting
  static String? packPath(String asset) {
    if (!asset.startsWith(packsRoot)) return null;
    final slash = asset.indexOf('/', packsRoot.length);
    return slash < 0 ? null : asset.substring(slash + 1);
  }

  Future<List<String>> _loadAssets() async {
    try {
      final manifest = await AssetManifest.loadFromAssetBundle(_bundle);
      return manifest
          .listAssets()
          .where((a) => a.startsWith(packsRoot))
          .toList();
    } on Object catch (e) {
      debugPrint('Clip manifest failed (ignored): $e');
      return const [];
    }
  }

  @override
  Future<bool> play(String path) async {
    try {
      final assets = await (_assets ??= _loadAssets());
      final asset = assets.where((a) => packPath(a) == path).firstOrNull;
      if (asset == null) return false;
      final p = _player ??= AudioPlayer();
      await p.setAsset(asset);
      // play() completes when the clip ends; nothing waits for that.
      unawaited(p.play().catchError((Object e) => debugPrint('Clip: $e')));
      return true;
    } on Object catch (e) {
      debugPrint('Clip failed (ignored): $e');
      return false;
    }
  }
}
