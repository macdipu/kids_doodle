import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_kids_doodle/core/games/idle_prompter.dart';

/// A clock the test moves by hand: timers fire when [advance] passes them.
class FakeTimers {
  Duration now = Duration.zero;
  final _timers = <_FakeTimer>[];

  Timer start(Duration after, void Function() callback) {
    final t = _FakeTimer(now + after, callback);
    _timers.add(t);
    return t;
  }

  void advance(Duration by) {
    final end = now + by;
    while (true) {
      final due = _timers.where((t) => t.isActive && t.at <= end).toList()
        ..sort((a, b) => a.at.compareTo(b.at));
      if (due.isEmpty) break;
      final t = due.first;
      now = t.at;
      t.fire();
    }
    now = end;
  }
}

class _FakeTimer implements Timer {
  _FakeTimer(this.at, this._callback);

  final Duration at;
  final void Function() _callback;
  bool _active = true;

  void fire() {
    _active = false;
    _callback();
  }

  @override
  void cancel() => _active = false;

  @override
  bool get isActive => _active;

  @override
  int get tick => _active ? 0 : 1;
}

void main() {
  late FakeTimers clock;
  late List<(Duration, int)> prompts;
  late IdlePrompter idle;

  setUp(() {
    clock = FakeTimers();
    prompts = [];
    idle = IdlePrompter(
      onIdle: (n) => prompts.add((clock.now, n)),
      startTimer: clock.start,
    );
  });

  test('first prompt after 5 s, as the trace idle hint (FR-TRC-04)', () {
    expect(IdlePrompter.defaultDelays.first, const Duration(seconds: 5));
    idle.start();
    clock.advance(const Duration(milliseconds: 4999));
    expect(prompts, isEmpty);
    clock.advance(const Duration(milliseconds: 1));
    expect(prompts, [(const Duration(seconds: 5), 1)]);
  });

  test('backs off 5 s, 8 s, 15 s, then stays quiet', () {
    idle.start();
    clock.advance(const Duration(minutes: 5));
    expect(prompts, [
      (const Duration(seconds: 5), 1),
      (const Duration(seconds: 13), 2),
      (const Duration(seconds: 28), 3),
    ]);
    expect(idle.waiting, isFalse);
    expect(idle.nextDelay, isNull);
  });

  test('a touch starts the wait again from the first delay', () {
    idle.start();
    clock.advance(const Duration(seconds: 13)); // two prompts
    expect(prompts, hasLength(2));
    clock.advance(const Duration(seconds: 4));
    idle.touch(); // at 17 s
    expect(idle.fired, 0);
    clock.advance(const Duration(seconds: 4));
    expect(prompts, hasLength(2), reason: 'the touch reset the wait');
    clock.advance(const Duration(seconds: 1));
    expect(prompts.last, (const Duration(seconds: 22), 1));
  });

  test('a touch after it went quiet wakes it again', () {
    idle.start();
    clock.advance(const Duration(minutes: 1));
    expect(prompts, hasLength(3));
    idle.touch();
    clock.advance(const Duration(seconds: 5));
    expect(prompts, hasLength(4));
    expect(prompts.last.$2, 1);
  });

  test('pause holds the prompts; resume waits the full delay again', () {
    idle.start();
    clock.advance(const Duration(seconds: 4));
    idle.pause();
    clock.advance(const Duration(minutes: 1));
    expect(prompts, isEmpty);
    idle
      ..touch() // a touch while paused does not arm it
      ..resume();
    clock.advance(const Duration(seconds: 4));
    expect(prompts, isEmpty);
    clock.advance(const Duration(seconds: 1));
    expect(prompts, hasLength(1));
  });

  test('stop ends the prompts until the next round starts', () {
    idle.start();
    clock.advance(const Duration(seconds: 2));
    idle
      ..stop()
      ..touch();
    clock.advance(const Duration(minutes: 1));
    expect(prompts, isEmpty);
    idle.start();
    clock.advance(const Duration(seconds: 5));
    expect(prompts, hasLength(1));
  });
}
