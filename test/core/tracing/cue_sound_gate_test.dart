import 'package:flutter_test/flutter_test.dart';
import 'package:smart_kids_doodle/core/tracing/cue_sound_gate.dart';
import 'package:smart_kids_doodle/core/tracing/trace_session.dart';

Duration ms(int v) => Duration(milliseconds: v);

void main() {
  test('off path sounds only on leaving the path, then waits', () {
    final gate = CueSoundGate();
    bool off(int t, {bool was = false}) =>
        gate.shouldSound(TraceCue.offPath, now: ms(t), wasOffPath: was);

    expect(off(0), isTrue);
    expect(off(16, was: true), isFalse, reason: 'still off the path');
    expect(off(400), isFalse, reason: 'left again too soon');
    expect(off(1499), isFalse);
    expect(off(1500), isTrue);
    expect(off(5000, was: true), isFalse);
  });

  test('wrong stroke sounds at most once per gap', () {
    final gate = CueSoundGate();
    bool wrong(int t) => gate.shouldSound(TraceCue.wrongStroke, now: ms(t));

    expect(wrong(0), isTrue);
    expect(wrong(300), isFalse);
    expect(wrong(600), isTrue);
  });

  test('wrong stroke and off path have separate gaps', () {
    final gate = CueSoundGate();
    expect(gate.shouldSound(TraceCue.wrongStroke, now: ms(0)), isTrue);
    expect(gate.shouldSound(TraceCue.offPath, now: ms(10)), isTrue);
  });

  test('other cues are silent', () {
    final gate = CueSoundGate();
    for (final cue in [
      TraceCue.none,
      TraceCue.strokeDone,
      TraceCue.letterDone,
    ]) {
      expect(gate.shouldSound(cue, now: Duration.zero), isFalse);
    }
  });
}
