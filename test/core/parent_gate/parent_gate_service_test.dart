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
}
