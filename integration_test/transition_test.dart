// Route transition times through the main child path and into Parent Zone
// (NFR-03 < 300 ms, docs/TESTING.md "Integration and performance tests").
//
// Run in profile mode on a device:
//
//   flutter drive --profile --no-dds --driver=test_driver/perf_driver.dart \
//     --target=integration_test/transition_test.dart -d <device>
//
// The driver writes build/perf/transition_summary.json. Skipped in debug.
//
// Method: just before the tap that starts a transition the test reads
// `Timeline.now`. A persistent frame callback then checks, at the end of
// every frame's build/layout/paint, the route that holds the destination
// screen and notes two frame numbers:
//
// - *shown*: the first frame where that route is the current one (the new
//   screen starts to appear);
// - *settled*: the first frame where it is current, its own animation has
//   completed and nothing above it is still animating out
//   (`secondaryAnimation` dismissed): the transition is over.
//
// Each frame number is matched to its `FrameTiming`, and the time reported
// is tap -> that frame's raster finish. Both clocks are the monotonic clock
// the engine and `Timeline.now` share on Android. Touch-panel and display
// latency come on top on a real phone.

import 'dart:developer' show Timeline;
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart' show kProfileMode;
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/app/app.dart';
import 'package:smart_kids_doodle/core/db/db_providers.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/parent_gate/parent_gate_providers.dart';
import 'package:smart_kids_doodle/core/progress/progress_providers.dart';
import 'package:smart_kids_doodle/core/widgets/game_button.dart';
import 'package:smart_kids_doodle/features/coloring/coloring_controller.dart';
import 'package:smart_kids_doodle/features/coloring/coloring_screen.dart';
import 'package:smart_kids_doodle/features/drawing/drawing_screen.dart';
import 'package:smart_kids_doodle/features/game_host/game_host_controller.dart';
import 'package:smart_kids_doodle/features/game_host/game_host_screen.dart';
import 'package:smart_kids_doodle/features/home_map/home_map_screen.dart';
import 'package:smart_kids_doodle/features/item_hub/item_hub_screen.dart';
import 'package:smart_kids_doodle/features/item_picker/item_picker_screen.dart';
import 'package:smart_kids_doodle/features/meet/meet_screen.dart';
import 'package:smart_kids_doodle/features/parent_gate/parent_gate_screen.dart';
import 'package:smart_kids_doodle/features/parent_zone/parent_zone_screen.dart';
import 'package:smart_kids_doodle/features/profile_select/profile_select_screen.dart';

import 'package:smart_kids_doodle/features/reward/reward_screen.dart';
import 'package:smart_kids_doodle/features/trace/trace_controller.dart';
import 'package:smart_kids_doodle/features/trace/trace_screen.dart';
import 'package:smart_kids_doodle/features/watch/watch_screen.dart';

import 'support/stroke_walk.dart';
import 'support/test_database.dart';
import 'support/wait.dart';

const card = 'latin_A';

class _Transition {
  _Transition(this.name, this.target);

  final String name;
  final Finder target;
  int tapUs = 0;
  int? shownFrame;
  int? settledFrame;
}

/// Notes, per transition, the frame where the destination route is shown
/// and the frame where it has settled (see the file comment).
class TransitionProbe {
  final _frames = <FrameTiming>[];
  final _done = <_Transition>[];
  _Transition? _pending;
  bool _started = false;

  void start() {
    if (_started) return;
    _started = true;
    SchedulerBinding.instance
      ..addTimingsCallback(_frames.addAll)
      ..addPersistentFrameCallback(_onFrame);
  }

  /// Starts timing [name] now; [target] finds the destination screen.
  void begin(String name, Finder target) {
    _pending = _Transition(name, target)..tapUs = Timeline.now;
  }

  /// Restarts the clock of the pending transition (when the tap that will
  /// finish an activity is not known in advance).
  void retap() => _pending?.tapUs = Timeline.now;

  bool get settled => _pending == null;

  void _onFrame(Duration _) {
    final p = _pending;
    if (p == null) return;
    final frame = PlatformDispatcher.instance.frameData.frameNumber;
    for (final element in p.target.evaluate()) {
      final route = ModalRoute.of(element);
      if (route == null || !route.isCurrent) continue;
      p.shownFrame ??= frame;
      if (route.animation?.status == AnimationStatus.completed &&
          (route.secondaryAnimation?.status ?? AnimationStatus.dismissed) ==
              AnimationStatus.dismissed) {
        p.settledFrame = frame;
        _done.add(p);
        _pending = null;
        return;
      }
    }
  }

  Future<Map<String, Object?>> report() async {
    // FrameTimings arrive in batches up to a second late.
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    SchedulerBinding.instance.removeTimingsCallback(_frames.addAll);
    final byNumber = {for (final f in _frames) f.frameNumber: f};
    double? at(int? frame, int tapUs) {
      final f = byNumber[frame];
      if (f == null) return null;
      return (f.timestampInMicroseconds(FramePhase.rasterFinish) - tapUs) /
          1000;
    }

    final rows = <Map<String, Object?>>[];
    final settled = <double>[];
    final shown = <double>[];
    for (final t in _done) {
      final s = at(t.settledFrame, t.tapUs);
      final f = at(t.shownFrame, t.tapUs);
      if (s != null) settled.add(s);
      if (f != null) shown.add(f);
      rows.add({'name': t.name, 'shown_ms': f, 'settled_ms': s});
    }
    double pct(List<double> v, double p) {
      if (v.isEmpty) return double.nan;
      final sorted = [...v]..sort();
      return sorted[math.min(sorted.length - 1, (p * sorted.length).floor())];
    }

    return {
      'transitions': rows,
      'count': rows.length,
      'shown_p50_ms': pct(shown, 0.5),
      'shown_p95_ms': pct(shown, 0.95),
      'settled_p50_ms': pct(settled, 0.5),
      'settled_p95_ms': pct(settled, 0.95),
      'settled_max_ms': settled.isEmpty ? null : settled.reduce(math.max),
    };
  }
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('route transitions on the child path and into Parent Zone', (
    tester,
  ) async {
    final db = openTestDatabase();
    addTearDown(db.close);
    final container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
    );
    addTearDown(container.dispose);
    // Two children, so Play on the splash leads to profile select.
    final repo = container.read(profileRepositoryProvider);
    final kid = (await tester.runAsync(
      () => repo.create(nickname: 'Mia', avatar: 'fox', ageBand: AgeBand.preK),
    ))!;
    await tester.runAsync(
      () => repo.create(nickname: 'Leo', avatar: 'cat', ageBand: AgeBand.preK),
    );

    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const App()),
    );
    await pumpUntilFound(tester, find.byKey(const Key('splash_play')));
    await pumpFor(tester, const Duration(seconds: 2));

    final probe = TransitionProbe()..start();

    Future<void> settle(String name) async {
      await pumpUntil(tester, () => probe.settled, reason: '$name to settle');
      // Let the new screen's own entrance animations and loads run, as a
      // child would see them, before the next tap.
      await pumpFor(tester, const Duration(milliseconds: 1200));
    }

    Future<void> go(String name, String key, Finder target) async {
      final f = find.byKey(Key(key));
      await pumpUntilFound(tester, f);
      await tester.ensureVisible(f);
      await tester.pump();
      probe.begin(name, target);
      await tester.tap(f);
      await settle(name);
    }

    bool enabled(String key) {
      final f = find.byKey(Key(key));
      return f.evaluate().isNotEmpty &&
          tester.widget<GameButton>(f).onPressed != null;
    }

    final home = find.byType(HomeMapScreen);
    final hub = find.byType(ItemHubScreen);
    final reward = find.byType(RewardScreen);

    // --- Splash -> profiles -> home map -> world -> hub. ---
    await go(
      'splash -> profiles',
      'splash_play',
      find.byType(ProfileSelectScreen),
    );
    await go('profiles -> home', 'profile_${kid.id}', home);
    await go(
      'home -> world items',
      'island_abcForest',
      find.byType(ItemPickerScreen),
    );
    await go('world items -> hub', 'card_$card', hub);

    // --- Meet and Watch (they unlock tracing). ---
    await go('hub -> meet', 'step_meet', find.byType(MeetScreen));
    await go('meet -> hub', 'next_button', hub);
    await go('hub -> watch', 'step_watch', find.byType(WatchScreen));
    await pumpFor(tester, const Duration(seconds: 5));
    await go('watch -> hub', 'next_button', hub);
    await pumpUntil(tester, () => enabled('step_dotTrace'), reason: 'trace');

    // --- Trace A; the last finger lift opens the reward. ---
    await go('hub -> trace', 'step_dotTrace', find.byType(TraceScreen));
    final trace = container.read(
      traceControllerProvider(card, TraceMode.dotGuide).notifier,
    );
    final traceOrigin = tester.getTopLeft(find.byKey(traceCanvasKey));
    final strokes = trace.session!.strokes;
    for (final (i, g) in strokes.indexed) {
      final gesture = await tester.startGesture(traceOrigin + g.start);
      for (final p in walk(g)) {
        await gesture.moveTo(traceOrigin + p);
      }
      if (i == strokes.length - 1) probe.begin('trace done -> reward', reward);
      await gesture.up();
      await tester.pump();
    }
    await settle('trace done -> reward');
    await go('reward -> hub (after trace)', 'next_button', hub);

    // --- Color A; the last fill opens the reward. ---
    await pumpUntil(tester, () => enabled('step_color'), reason: 'color');
    await go('hub -> coloring', 'step_color', find.byType(ColoringScreen));
    final coloring = container.read(
      coloringControllerProvider('page_$card', card).notifier,
    );
    final geo = coloring.geometry!;
    final colorOrigin = tester.getTopLeft(find.byKey(coloringCanvasKey));
    final fit = geo.fit(tester.getSize(find.byKey(coloringCanvasKey)));
    Offset pointIn(String id) {
      final r = geo.regions.firstWhere((r) => r.id == id);
      for (var y = r.bounds.top; y <= r.bounds.bottom; y += 6) {
        for (var x = r.bounds.left; x <= r.bounds.right; x += 6) {
          if (geo.hit(Offset(x, y)) == id) {
            return colorOrigin + fit.toCanvas(Offset(x, y));
          }
        }
      }
      throw StateError('no tappable point in $id');
    }

    probe.begin('coloring done -> reward', reward);
    for (final (i, region) in geo.regions.indexed) {
      await tester.tap(find.byKey(Key('swatch_${i % 12}')));
      await tester.pump();
      probe.retap();
      await tester.tapAt(pointIn(region.id));
      await pumpFor(tester, const Duration(milliseconds: 400));
    }
    await settle('coloring done -> reward');
    await go('reward -> hub (after coloring)', 'next_button', hub);

    // --- Play: letter to picture; the last right answer opens the reward.
    await pumpUntil(tester, () => enabled('step_play'), reason: 'play');
    await go('hub -> game', 'step_play', find.byType(GameHostScreen));
    final game = gameHostControllerProvider(card);
    final host = container.read(game.notifier);
    probe.begin('game done -> reward', reward);
    // The reward replaces the game screen and disposes its provider, so
    // `done` can read false again: the reward on screen ends the game too.
    bool over() => reward.evaluate().isNotEmpty || container.read(game).done;
    while (!over()) {
      await pumpUntil(
        tester,
        () =>
            over() ||
            (host.wordPicture != null && !host.wordPicture!.isComplete),
        reason: 'next round',
      );
      if (over()) break;
      probe.retap();
      await tester.tap(
        find.byKey(Key('word_choice_${host.wordPicture!.answerIndex}')),
      );
      await pumpFor(tester, const Duration(milliseconds: 300));
    }
    await settle('game done -> reward');
    await go('reward -> hub (after game)', 'next_button', hub);

    // --- Home, drawing and back. ---
    await go('hub -> home', 'home_button', home);
    await go('home -> drawing', 'draw_button', find.byType(DrawingScreen));
    await go('drawing -> home', 'home_button', home);

    // --- Parent gate -> Parent Zone -> profiles. ---
    await go(
      'home -> parent gate',
      'grownups_button',
      find.byType(ParentGateScreen),
    );
    final answer = container.read(parentGateServiceProvider).challenge.answer;
    for (final d in '$answer'.split('')) {
      await tester.tap(find.byKey(Key('pad_$d')));
      await tester.pump();
    }
    await go(
      'parent gate -> parent zone',
      'pad_ok',
      find.byType(ParentZoneScreen),
    );
    await go(
      'parent zone -> profiles',
      'parent_done',
      find.byType(ProfileSelectScreen),
    );

    final summary = await probe.report();
    (binding.reportData ??= <String, dynamic>{})['transitions'] = summary;
    for (final row in summary['transitions']! as List) {
      debugPrint('TRANSITION $row');
    }
    debugPrint(
      'TRANSITION p95 shown ${summary['shown_p95_ms']} ms, '
      'settled ${summary['settled_p95_ms']} ms',
    );
  }, skip: !kProfileMode);
}
