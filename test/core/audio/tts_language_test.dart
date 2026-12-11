import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:smart_kids_doodle/core/audio/audio_service.dart';

/// Records the calls the service makes on the engine.
class FakeTts implements FlutterTts {
  final calls = <String>[];
  bool failLanguage = false;

  @override
  Future<dynamic> setLanguage(String language) async {
    calls.add('lang $language');
    if (failLanguage) throw Exception('no such voice');
  }

  @override
  Future<dynamic> speak(String text, {bool focus = false}) async =>
      calls.add('say $text');

  @override
  Future<dynamic> stop() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

void main() {
  test('the TTS language follows the phrase, set only when it '
      'changes (FR-LOC-01)', () async {
    final tts = FakeTts();
    final service = TtsAudioService(tts: tts, unlockOnPrime: false);

    await service.speak('Hello', language: 'en-US');
    await service.speak('Again', language: 'en-US');
    await service.speak('Zub', language: 'zz-ZZ');
    await service.speak('Same voice');

    expect(tts.calls, [
      'lang en-US',
      'say Hello',
      'say Again',
      'lang zz-ZZ',
      'say Zub',
      'say Same voice',
    ]);
  });

  test('a language the device lacks still speaks, never throws', () async {
    final tts = FakeTts()..failLanguage = true;
    final service = TtsAudioService(tts: tts, unlockOnPrime: false);

    await service.speak('Zub', language: 'zz-ZZ');

    expect(tts.calls, ['lang zz-ZZ', 'say Zub']);
  });
}
