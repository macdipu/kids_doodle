import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_kids_doodle/core/parent_gate/parent_gate_service.dart';

void main() {
  var now = DateTime.utc(2026, 1, 1, 12);
  late ParentGateService gate;

  setUp(() {
    now = DateTime.utc(2026, 1, 1, 12);
    gate = ParentGateService(random: Random(1), clock: () => now);
  });

  String wrong() => '${gate.challenge.answer + 1}';

  test('numberToWords spells 0..99', () {
    expect(numberToWords(0), 'zero');
    expect(numberToWords(13), 'thirteen');
    expect(numberToWords(20), 'twenty');
    expect(numberToWords(24), 'twenty-four');
    expect(numberToWords(99), 'ninety-nine');
  });

  test('challenges are two-digit and the prompt spells the answer', () {
    for (var i = 0; i < 200; i++) {
      final c = gate.newChallenge();
      expect(c.answer, inInclusiveRange(10, 99));
      expect(c.prompt, 'Type ${numberToWords(c.answer)}');
    }
  });

  test('a correct answer passes and opens a fresh window', () {
    expect(gate.isFresh, isFalse);
    final r = gate.verify('${gate.challenge.answer}');
    expect(r.status, GateStatus.passed);
    expect(gate.isFresh, isTrue);
  });

  test('the fresh window lasts 5 minutes then expires', () {
    gate.verify('${gate.challenge.answer}');
    now = now.add(const Duration(minutes: 4, seconds: 59));
    expect(gate.isFresh, isTrue);
    now = now.add(const Duration(seconds: 2));
    expect(gate.isFresh, isFalse);
  });

  test('revoke ends the fresh window', () {
    gate.verify('${gate.challenge.answer}');
    gate.revoke();
    expect(gate.isFresh, isFalse);
  });

  test('wrong answers count down, the third locks for 60 s', () {
    final first = gate.verify(wrong());
    expect(first.status, GateStatus.wrong);
    expect(first.attemptsLeft, 2);
    expect(gate.verify(wrong()).attemptsLeft, 1);
    expect(gate.verify(wrong()).status, GateStatus.lockedOut);
    expect(gate.isLockedOut, isTrue);
    expect(gate.lockoutRemaining, const Duration(seconds: 60));
  });

  test('while locked even the right answer is refused', () {
    for (var i = 0; i < 3; i++) {
      gate.verify(wrong());
    }
    final r = gate.verify('${gate.challenge.answer}');
    expect(r.status, GateStatus.lockedOut);
    expect(gate.isFresh, isFalse);
  });

  test('the lockout ends after 60 s and the gate works again', () {
    for (var i = 0; i < 3; i++) {
      gate.verify(wrong());
    }
    now = now.add(const Duration(seconds: 61));
    expect(gate.isLockedOut, isFalse);
    expect(gate.verify('${gate.challenge.answer}').status, GateStatus.passed);
  });

  test('a wrong answer issues a new challenge; non-numbers are wrong', () {
    final before = gate.challenge;
    gate.verify('abc');
    expect(identical(gate.challenge, before), isFalse);
  });

  group('lockout survives a restart', () {
    late MemoryStore store;

    setUp(() => store = MemoryStore());

    ParentGateService make() =>
        ParentGateService(random: Random(1), clock: () => now, store: store);

    Future<void> lockOut(ParentGateService g) async {
      for (var i = 0; i < 3; i++) {
        g.verify('${g.challenge.answer + 1}');
      }
      await Future<void>.delayed(Duration.zero); // let the save finish
    }

    test('a new service still sees the lockout', () async {
      final first = make();
      await lockOut(first);
      expect(first.isLockedOut, isTrue);

      final restarted = make();
      expect(restarted.isLockedOut, isFalse); // nothing loaded yet
      await restarted.restore();
      expect(restarted.isLockedOut, isTrue);
      expect(
        restarted.verify('${restarted.challenge.answer}').status,
        GateStatus.lockedOut,
      );
    });

    test('an expired lockout is forgotten', () async {
      await lockOut(make());
      now = now.add(const Duration(seconds: 61));
      final restarted = make();
      await restarted.restore();
      expect(restarted.isLockedOut, isFalse);
    });

    test('passing clears the saved lockout', () async {
      final first = make();
      await lockOut(first);
      now = now.add(const Duration(seconds: 61));
      expect(
        first.verify('${first.challenge.answer}').status,
        GateStatus.passed,
      );
      await Future<void>.delayed(Duration.zero);
      expect(store.value, isNull);
    });

    test('a store that fails does not break the gate', () async {
      final g = ParentGateService(
        random: Random(1),
        clock: () => now,
        store: BrokenStore(),
      );
      await g.restore();
      for (var i = 0; i < 3; i++) {
        g.verify('${g.challenge.answer + 1}');
      }
      expect(g.isLockedOut, isTrue);
    });
  });
}

class MemoryStore implements GateLockoutStore {
  DateTime? value;

  @override
  Future<DateTime?> load() async => value;

  @override
  Future<void> save(DateTime? lockedUntil) async => value = lockedUntil;
}

class BrokenStore implements GateLockoutStore {
  @override
  Future<DateTime?> load() => throw StateError('no disk');

  @override
  Future<void> save(DateTime? lockedUntil) => throw StateError('no disk');
}
