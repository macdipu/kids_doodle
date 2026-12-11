import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:smart_kids_doodle/core/audio/audio_primer.dart';

/// Primes every audio output once, on the splash play tap (FR-ONB-01,
/// ADR-052).
///
/// The splash fires [unlock] and does not wait for it, so navigation is
/// never held up. The returned future completes within [timeout] even if an
/// output hangs, and never throws.
class AudioUnlock {
  AudioUnlock(this._primers, {this.timeout = const Duration(seconds: 3)});

  final List<AudioPrimer> _primers;

  /// The longest [unlock] waits for the outputs.
  final Duration timeout;

  Future<void>? _done;

  /// Whether [unlock] has been called.
  bool get started => _done != null;

  /// Primes all outputs; later calls return the first call's future.
  Future<void> unlock() => _done ??= _run();

  Future<void> _run() async {
    final jobs = <Future<void>>[];
    for (final primer in _primers) {
      try {
        // Started in this call stack, so each primer still sees the gesture.
        jobs.add(
          primer.prime().catchError(
            (Object e) => debugPrint('Audio prime failed (ignored): $e'),
          ),
        );
      } on Object catch (e) {
        debugPrint('Audio prime failed (ignored): $e');
      }
    }
    try {
      await Future.wait(jobs).timeout(timeout);
    } on Object catch (e) {
      debugPrint('Audio prime incomplete (ignored): $e');
    }
  }
}
