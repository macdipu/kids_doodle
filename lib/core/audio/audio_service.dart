import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:smart_kids_doodle/core/audio/audio_primer.dart';

/// Voice output. v1 uses on-device text-to-speech only (decided 2026-12-10);
/// recorded clips can be added later behind the same interface.
abstract class AudioService {
  /// Speaks [text], in TTS [language] (`en-US`) when given; null keeps the
  /// current one. Never throws: a child must not see audio errors.
  Future<void> speak(String text, {String? language});

  Future<void> stop();
}

/// Speaks only while [isOn] says so (the active child's "voice" setting).
class VoiceGate implements AudioService, AudioPrimer {
  VoiceGate(this._inner, this.isOn);

  final AudioService _inner;
  final bool Function() isOn;

  /// Primes the voice even when it is off: priming makes no sound, and the
  /// parent may turn the voice on later in the session.
  @override
  Future<void> prime() async {
    final inner = _inner;
    if (inner is AudioPrimer) await (inner as AudioPrimer).prime();
  }

  @override
  Future<void> speak(String text, {String? language}) async {
    if (isOn()) await _inner.speak(text, language: language);
  }

  @override
  Future<void> stop() => _inner.stop();
}

class TtsAudioService implements AudioService, AudioPrimer {
  /// [onSpeaking] hears when the voice starts and stops, so music can duck
  /// under it (FR-AUD-02). [unlockOnPrime] defaults to the web, where
  /// speech synthesis waits for a gesture.
  TtsAudioService({FlutterTts? tts, this.onSpeaking, bool? unlockOnPrime})
    : _tts = tts ?? FlutterTts(),
      _unlockOnPrime = unlockOnPrime ?? kIsWeb {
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
  final bool _unlockOnPrime;
  var _primed = false;

  /// The language last set on the engine; null until the first one.
  String? _language;

  /// On the web, speaks a blank utterance from the tap so the browser lets
  /// later speech through (FR-ONB-01, ADR-054). Elsewhere the engine needs
  /// no gesture, so nothing happens. Never ducks music for long: the blank
  /// utterance ends at once.
  @override
  Future<void> prime() async {
    if (!_unlockOnPrime || _primed) return;
    _primed = true;
    try {
      // flutter_tts drops an empty string on the web, so a single space.
      await _tts.speak(' ');
    } on Object catch (e) {
      debugPrint('TTS prime failed (ignored): $e');
    }
  }

  void _said({required bool speaking}) => onSpeaking?.call(speaking: speaking);

  @override
  Future<void> speak(String text, {String? language}) async {
    try {
      await _tts.stop();
      await _setLanguage(language);
      // Duck at once rather than wait for the engine's start event.
      _said(speaking: true);
      await _tts.speak(text);
    } on Object catch (e) {
      _said(speaking: false);
      debugPrint('TTS failed (ignored): $e');
    }
  }

  /// Switches the engine to [language] when it changes (FR-LOC-01). A
  /// language the device lacks keeps the current voice: never an error.
  Future<void> _setLanguage(String? language) async {
    if (language == null || language == _language) return;
    _language = language;
    try {
      await _tts.setLanguage(language);
    } on Object catch (e) {
      debugPrint('TTS language $language failed (ignored): $e');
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
