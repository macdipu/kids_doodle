import 'dart:async';

import 'package:smart_kids_doodle/core/audio/audio_primer.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';

/// Plays one looping track at a time. Never throws: a child must not see
/// audio errors.
abstract class MusicPlayer {
  /// Starts [track] (an asset path) looping at [volume], replacing any other.
  Future<void> play(String track, double volume);

  Future<void> setVolume(double volume);

  Future<void> stop();
}

/// A [MusicPlayer] that can load a track before it is needed and unlock
/// playback on the first tap (FR-ONB-01, ADR-054).
abstract interface class MusicPreloader {
  /// Loads [track] (an asset path) without making a sound, so a later
  /// `play` of it starts at once; on the web this also unlocks playback.
  /// Call it from a tap handler. Never throws.
  Future<void> preload(String track);
}

/// Background music (FR-AUD-02, ADR-045): which loop plays where, and how
/// loud. Pure Dart; the app feeds it the route, the child's music setting
/// and whether the voice is speaking.
class MusicDirector implements AudioPrimer {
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

  var _clip = false;

  /// Speech or a recorded voice clip is playing (ADR-063).
  bool get _ducked => _speaking || _clip;

  double get volume => _level * baseVolume * (_ducked ? duck : 1);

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
    final was = volume;
    _speaking = speaking;
    if (_track != null && volume != was) unawaited(_player.setVolume(volume));
  }

  /// A recorded voice clip started or stopped (ADR-063). Music stays ducked
  /// while either speech or a clip plays, so speech cut short by a clip
  /// does not bring the music back up under it.
  void setClipPlaying({required bool playing}) {
    if (_clip == playing) return;
    final was = volume;
    _clip = playing;
    if (_track != null && volume != was) unawaited(_player.setVolume(volume));
  }

  void _apply() {
    final next = _level > 0 ? trackFor(_path) : null;
    if (next == _track) return;
    _track = next;
    unawaited(next == null ? _player.stop() : _player.play(next, volume));
  }

  /// Where the child lands after the splash, so its tune is the one to
  /// preload.
  static const firstPath = '/home';

  /// Preloads the first tune (and unlocks playback on the web) when the
  /// player can; nothing when music is off (FR-ONB-01).
  @override
  Future<void> prime() async {
    final player = _player;
    final track = trackFor(firstPath);
    if (player is! MusicPreloader || track == null || _level <= 0) return;
    await (player as MusicPreloader).preload(track);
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
