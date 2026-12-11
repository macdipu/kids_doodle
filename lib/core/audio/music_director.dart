import 'dart:async';

import 'package:smart_kids_doodle/core/domain/enums.dart';

/// Plays one looping track at a time. Never throws: a child must not see
/// audio errors.
abstract class MusicPlayer {
  /// Starts [track] (an asset path) looping at [volume], replacing any other.
  Future<void> play(String track, double volume);

  Future<void> setVolume(double volume);

  Future<void> stop();
}

/// Background music (FR-AUD-02, ADR-045): which loop plays where, and how
/// loud. Pure Dart; the app feeds it the route, the child's music setting
/// and whether the voice is speaking.
class MusicDirector {
  MusicDirector(this._player, {this.worldOfCard});

  /// Music is quiet under everything: the child's level (0 to 1) is
  /// scaled by this.
  static const baseVolume = 0.5;

  /// While the voice speaks, music drops to 20% (FR-AUD-02 acceptance).
  static const duck = 0.2;

  final MusicPlayer _player;

  /// The world a card belongs to, for card screens; null if unknown.
  final WorldId? Function(String cardId)? worldOfCard;

  String? _track;
  var _level = 0.6;
  var _speaking = false;
  var _path = '';

  /// The track playing now (an asset path), or null for silence.
  String? get track => _track;

  double get volume => _level * baseVolume * (_speaking ? duck : 1);

  /// The track for a route: one per world inside a world or card, a home
  /// tune on the child's menus, art music while drawing or colouring, and
  /// silence on the splash, profile select, gate, rest screen and Parent
  /// Zone (grown-up screens).
  String? trackFor(String path) {
    final parts = Uri.parse(path).pathSegments;
    if (parts.isEmpty) return null;
    String asset(String id) => 'assets/music/$id.wav';
    switch (parts.first) {
      case 'home' || 'activities' || 'reward' || 'stickers' || 'gallery':
        return asset('home');
      case 'world' when parts.length > 1:
        final world = WorldId.values.asNameMap()[parts[1]];
        return asset(world?.name ?? 'home');
      case 'card' when parts.length > 1:
        final world = worldOfCard?.call(Uri.decodeComponent(parts[1]));
        return asset(world?.name ?? 'home');
      case 'coloring' || 'draw':
        return asset(WorldId.artStudio.name);
    }
    return null;
  }

  /// The child moved to [path].
  void setLocation(String path) {
    _path = path;
    _apply();
  }

  /// The child's music level, 0 (off) to 1 (Parent Zone).
  void setLevel(double level) {
    if (_level == level) return;
    _level = level;
    if (_track != null && level > 0) unawaited(_player.setVolume(volume));
    _apply();
  }

  /// The voice started or stopped speaking.
  void setSpeaking({required bool speaking}) {
    if (_speaking == speaking) return;
    _speaking = speaking;
    if (_track != null) unawaited(_player.setVolume(volume));
  }

  void _apply() {
    final next = _level > 0 ? trackFor(_path) : null;
    if (next == _track) return;
    _track = next;
    unawaited(next == null ? _player.stop() : _player.play(next, volume));
  }

  Future<void> dispose() => _player.stop();
}

/// Plays nothing: for platforms without a music backend (desktop hosts,
/// where tests run).
class SilentMusicPlayer implements MusicPlayer {
  const SilentMusicPlayer();

  @override
  Future<void> play(String track, double volume) async {}

  @override
  Future<void> setVolume(double volume) async {}

  @override
  Future<void> stop() async {}
}
