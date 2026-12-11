import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_kids_doodle/core/audio/audio_primer.dart';
import 'package:smart_kids_doodle/core/audio/audio_service.dart';
import 'package:smart_kids_doodle/core/audio/audio_unlock.dart';

class CountingPrimer implements AudioPrimer {
  CountingPrimer([this.result]);

  /// What [prime] returns; null completes at once.
  final Future<void> Function()? result;
  int calls = 0;

  @override
  Future<void> prime() {
    calls++;
    return result?.call() ?? Future<void>.value();
  }
}

class ThrowingPrimer implements AudioPrimer {
  @override
  Future<void> prime() => throw StateError('no audio');
}

class PlainAudio implements AudioService {
  @override
  Future<void> speak(String text, {String? language}) async {}

  @override
  Future<void> stop() async {}
}

void main() {
  test('primes every output once, inside the tap (FR-ONB-01)', () async {
    final a = CountingPrimer();
    final b = CountingPrimer();
    final unlock = AudioUnlock([a, b]);
    expect(unlock.started, isFalse);
    final first = unlock.unlock();
    // Started before any await, so the browser still sees the gesture.
    expect((a.calls, b.calls), (1, 1));
    expect(unlock.unlock(), same(first));
    await first;
    await unlock.unlock();
    expect((a.calls, b.calls), (1, 1));
    expect(unlock.started, isTrue);
  });

  test('a failing output is ignored; the others still prime', () async {
    final ok = CountingPrimer();
    final unlock = AudioUnlock([
      ThrowingPrimer(),
      CountingPrimer(() async => throw StateError('decode')),
      ok,
    ]);
    await expectLater(unlock.unlock(), completes);
    expect(ok.calls, 1);
  });

  test('an output that hangs cannot hold the unlock past the timeout', () {
    final never = Completer<void>();
    final unlock = AudioUnlock([
      CountingPrimer(() => never.future),
    ], timeout: const Duration(milliseconds: 50));
    return expectLater(
      unlock.unlock().timeout(const Duration(seconds: 2)),
      completes,
    );
  });

  group('voice', () {
    TestWidgetsFlutterBinding.ensureInitialized();
    const channel = MethodChannel('flutter_tts');
    late List<MethodCall> calls;

    setUp(() {
      calls = [];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            calls.add(call);
            return 1;
          });
    });

    tearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null),
    );

    List<Object?> spoken() => [
      for (final c in calls)
        if (c.method == 'speak') c.arguments,
    ];

    test('on the web the first tap speaks one blank utterance', () async {
      final tts = TtsAudioService(unlockOnPrime: true);
      await tts.prime();
      await tts.prime();
      expect(spoken(), [' ']);
    });

    test('elsewhere priming the voice says nothing', () async {
      await TtsAudioService(unlockOnPrime: false).prime();
      expect(spoken(), isEmpty);
    });

    test('the voice is primed even when the parent turned it off', () async {
      final gate = VoiceGate(TtsAudioService(unlockOnPrime: true), () => false);
      await gate.prime();
      expect(spoken(), [' ']);
      // An output that cannot be primed is skipped quietly.
      await expectLater(VoiceGate(PlainAudio(), () => true).prime(), completes);
    });
  });
}
