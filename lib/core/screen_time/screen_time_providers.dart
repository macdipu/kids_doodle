import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:smart_kids_doodle/core/db/db_providers.dart';
import 'package:smart_kids_doodle/core/db/screen_time_dao.dart';
import 'package:smart_kids_doodle/core/progress/progress_providers.dart';
import 'package:smart_kids_doodle/core/screen_time/screen_time_tracker.dart';

part 'screen_time_providers.g.dart';

/// True while the active child has used up today's limit; the router sends
/// child screens to the time's-up screen.
@Riverpod(keepAlive: true)
class TimesUp extends _$TimesUp {
  @override
  bool build() => false;

  void set({required bool value}) => state = value;
}

/// How often play time is added to the day's total.
const screenTimeTick = Duration(seconds: 5);

/// Starts counting for the active child. Watched once by the app.
@Riverpod(keepAlive: true)
ScreenTimeTracker screenTimeTracker(Ref ref) {
  final tracker = ScreenTimeTracker(
    () => ScreenTimeDao(ref.read(appDatabaseProvider)),
    onChange: ({required timeUp}) =>
        ref.read(timesUpProvider.notifier).set(value: timeUp),
  );
  Timer? timer;
  void sync() {
    // The timer only runs while a limit is set, so an unlimited child (and
    // every test that sets none) has no pending timer.
    if (tracker.isTracking && timer == null) {
      timer = Timer.periodic(
        screenTimeTick,
        (_) => unawaited(tracker.tick(screenTimeTick.inSeconds)),
      );
    } else if (!tracker.isTracking) {
      timer?.cancel();
      timer = null;
    }
  }

  final observer = _Lifecycle((paused) => tracker.paused = paused);
  WidgetsBinding.instance.addObserver(observer);
  ref
    ..onDispose(() {
      timer?.cancel();
      WidgetsBinding.instance.removeObserver(observer);
    })
    ..listen(activeProfileProvider, (_, next) async {
      await tracker.setProfile(next.value);
      sync();
    }, fireImmediately: true);
  return tracker;
}

class _Lifecycle with WidgetsBindingObserver {
  _Lifecycle(this._onPaused);

  final void Function(bool paused) _onPaused;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) =>
      _onPaused(state != AppLifecycleState.resumed);
}
