import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Voice output. v1 uses on-device text-to-speech only (decided 2026-12-10);
/// recorded clips can be added later behind the same interface.
abstract class AudioService {
  /// Speaks [text]. Never throws: a child must not see audio errors.
  Future<void> speak(String text);

  Future<void> stop();
}

/// Speaks only while [isOn] says so (the active child's "voice" setting).
class VoiceGate implements AudioService {
  VoiceGate(this._inner, this.isOn);

  final AudioService _inner;
  final bool Function() isOn;

  @override
  Future<void> speak(String text) async {
    if (isOn()) await _inner.speak(text);
  }

  @override
  Future<void> stop() => _inner.stop();
}

class TtsAudioService implements AudioService {
  /// [onSpeaking] hears when the voice starts and stops, so music can duck
  /// under it (FR-AUD-02).
  TtsAudioService({FlutterTts? tts, this.onSpeaking})
    : _tts = tts ?? FlutterTts() {
    try {
      _tts
        ..setStartHandler(() => _said(speaking: true))
        ..setCompletionHandler(() => _said(speaking: false))
        ..setCancelHandler(() => _said(speaking: false))
        ..setErrorHandler((_) => _said(speaking: false));
    } on Object catch (e) {
      debugPrint('TTS handlers failed (ignored): $e');
    }
  }

  final FlutterTts _tts;
  final void Function({required bool speaking})? onSpeaking;

  void _said({required bool speaking}) => onSpeaking?.call(speaking: speaking);

  @override
  Future<void> speak(String text) async {
    try {
      await _tts.stop();
      // Duck at once rather than wait for the engine's start event.
      _said(speaking: true);
      await _tts.speak(text);
    } on Object catch (e) {
      _said(speaking: false);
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
