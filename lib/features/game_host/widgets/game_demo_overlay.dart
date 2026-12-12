import 'dart:async';

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/games/game_demo.dart';
import 'package:smart_kids_doodle/core/widgets/pointing_hand.dart';
import 'package:smart_kids_doodle/features/game_host/game_host_controller.dart';

const gameDemoHandKey = Key('game_demo_hand');

/// The demo hand over any game board (ADR-070): it plays the controller's
/// [GameHostController.demo] once, the same hand as the hub's "tap here"
/// hand, and writes where it is to [GameHostController.demoFrame] so a
/// drag board can draw the piece it carries. It ignores touches; the
/// screen stops it on any touch.
///
/// It also tells the controller when the game is out of view (the app in
/// the background, or a dialog or another screen on top), so the idle
/// prompt waits.
class GameDemoOverlay extends StatefulWidget {
  const GameDemoOverlay({required this.controller, super.key});

  /// Hand size (dp).
  static const handSize = 72.0;

  final GameHostController controller;

  @override
  State<GameDemoOverlay> createState() => _GameDemoOverlayState();
}

class _GameDemoOverlayState extends State<GameDemoOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(vsync: this)
    ..addListener(_tick)
    ..addStatusListener(_status);
  late final AppLifecycleListener _life;
  DemoRun? _run;
  bool _resumed = true;
  bool _current = true;

  GameHostController get _c => widget.controller;

  @override
  void initState() {
    super.initState();
    _resumed = switch (SchedulerBinding.instance.lifecycleState) {
      null || AppLifecycleState.resumed => true,
      _ => false,
    };
    _life = AppLifecycleListener(
      onStateChange: (s) {
        _resumed = s == AppLifecycleState.resumed;
        _sync();
      },
    );
    _c.demo.addListener(_onDemo);
    _onDemo();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _current = ModalRoute.isCurrentOf(context) ?? true;
    _sync();
  }

  @override
  void dispose() {
    _c.demo.removeListener(_onDemo);
    _life.dispose();
    _anim.dispose();
    super.dispose();
  }

  /// Tells the controller whether the game is in view, after this frame
  /// (it may stop the hand, which rebuilds this widget).
  void _sync() {
    final active = _resumed && _current;
    scheduleMicrotask(() {
      if (mounted) _c.setActive(active: active);
    });
  }

  void _onDemo() {
    final run = _c.demo.value;
    _run = run;
    if (run == null) {
      _anim.stop();
      return;
    }
    _anim
      ..duration = run.move.duration
      ..forward(from: 0);
  }

  void _tick() {
    final run = _run;
    if (run == null || _c.disposed || !identical(_c.demo.value, run)) return;
    _c.demoFrame.value = run.move.frameAt(_anim.value);
  }

  void _status(AnimationStatus s) {
    final run = _run;
    if (s == AnimationStatus.completed && run != null) _c.demoDone(run);
  }

  @override
  Widget build(BuildContext context) {
    const size = GameDemoOverlay.handSize;
    final tip = Offset(PointingHand.tip.dx * size, PointingHand.tip.dy * size);
    return IgnorePointer(
      child: ValueListenableBuilder<DemoFrame?>(
        valueListenable: _c.demoFrame,
        builder: (context, f, _) {
          if (f == null) return const SizedBox.expand();
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: f.hand.dx - tip.dx,
                top: f.hand.dy - tip.dy,
                child: Opacity(
                  opacity: f.opacity.clamp(0.0, 1.0),
                  child: Transform.scale(
                    scale: f.pressed ? 0.85 : 1,
                    alignment: Alignment(
                      PointingHand.tip.dx * 2 - 1,
                      PointingHand.tip.dy * 2 - 1,
                    ),
                    child: const PointingHand(
                      key: gameDemoHandKey,
                      size: size,
                      tapping: false,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
