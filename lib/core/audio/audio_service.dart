import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Voice output. v1 uses on-device text-to-speech only (decided 2026-12-10);
/// recorded clips can be added later behind the same interface.
abstract class AudioService {
  /// Speaks [text]. Never throws: a child must not see audio errors.
  Future<void> speak(String text);

  Future<void> stop();
}

class TtsAudioService implements AudioService {
  TtsAudioService([FlutterTts? tts]) : _tts = tts ?? FlutterTts();

  final FlutterTts _tts;

  @override
  Future<void> speak(String text) async {
    try {
      await _tts.stop();
      await _tts.speak(text);
    } on Object catch (e) {
      debugPrint('TTS failed (ignored): $e');
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _tts.stop();
    } on Object catch (e) {
      debugPrint('TTS stop failed (ignored): $e');
    }
  }
}
