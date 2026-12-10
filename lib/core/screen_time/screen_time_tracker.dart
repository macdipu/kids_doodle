import 'package:flutter/foundation.dart';
import 'package:smart_kids_doodle/core/db/screen_time_dao.dart';
import 'package:smart_kids_doodle/core/domain/profile_models.dart';

/// Local calendar day as `yyyy-MM-dd` (the `screen_time.day` key).
String dayKey(DateTime t) {
  final l = t.toLocal();
  return '${l.year.toString().padLeft(4, '0')}-'
      '${l.month.toString().padLeft(2, '0')}-'
      '${l.day.toString().padLeft(2, '0')}';
}

/// True once a child has used up the daily limit. A limit of 0 means no limit.
bool isTimeUp({required int usedSeconds, required int limitMin}) =>
    limitMin > 0 && usedSeconds >= limitMin * 60;

/// Counts the active child's foreground time against the daily limit
/// (FR-PAR-04). It only tracks while a limit is set, so children without a
/// limit cost nothing. Time in the Parent Zone also counts while that child
/// is still the active profile.
class ScreenTimeTracker {
  ScreenTimeTracker(
    this._daoFactory, {
    required this.onChange,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  /// Resolved on first use, so children without a limit never open the
  /// database through the tracker.
  final ScreenTimeDao Function() _daoFactory;
  late final ScreenTimeDao _dao = _daoFactory();
  final DateTime Function() _now;

  /// Called with true when time is up and false when it is not.
  final void Function({required bool timeUp}) onChange;

  ChildProfile? _profile;
  String _day = '';
  int _used = 0;
  bool _timeUp = false;

  /// Set while the app is in the background; no time is counted.
  bool paused = false;

  bool get timeUp => _timeUp;
  int get usedSeconds => _used;

  /// Whether ticking does anything (a child with a limit is active).
  bool get isTracking => (_profile?.settings.dailyLimitMin ?? 0) > 0;

  /// Switches child, or reloads after the parent changed the limit.
  Future<void> setProfile(ChildProfile? profile) async {
    _profile = profile;
    if (!isTracking) {
      _used = 0;
      _set(false);
      return;
    }
    try {
      _day = dayKey(_now());
      _used = await _dao.seconds(profile!.id, _day);
    } on Object catch (e) {
      debugPrint('Loading screen time failed (ignored): $e');
      _used = 0;
    }
    _set(
      isTimeUp(usedSeconds: _used, limitMin: profile!.settings.dailyLimitMin),
    );
  }

  /// Adds [seconds] of play. Does nothing when paused, unlimited or done.
  Future<void> tick(int seconds) async {
    final p = _profile;
    if (p == null || !isTracking || paused || _timeUp) return;
    try {
      final today = dayKey(_now());
      if (today != _day) {
        _day = today;
        _used = await _dao.seconds(p.id, today);
      }
      _used += seconds;
      await _dao.add(p.id, today, seconds);
    } on Object catch (e) {
      debugPrint('Saving screen time failed (ignored): $e');
    }
    _set(isTimeUp(usedSeconds: _used, limitMin: p.settings.dailyLimitMin));
  }

  void _set(bool value) {
    if (value == _timeUp) return;
    _timeUp = value;
    onChange(timeUp: value);
  }
}
