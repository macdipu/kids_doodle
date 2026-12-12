import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Picks the praise line a reward says (UX audit minor 13): any of the
/// voice pack's `praise.*` lines, never the one said last time, so the
/// child does not hear "Great job!" twice in a row.
class PraiseChooser {
  PraiseChooser([Random? random]) : _random = random ?? Random();

  final Random _random;
  String? _last;

  /// One of [keys], not the last one picked when there is another; null
  /// when [keys] is empty (silence, never an error).
  String? next(List<String> keys) {
    if (keys.isEmpty) return null;
    final options = keys.length > 1
        ? [
            for (final k in keys)
              if (k != _last) k,
          ]
        : keys;
    return _last = options[_random.nextInt(options.length)];
  }
}

/// One chooser for the app's lifetime, so no repeat spans rewards.
final praiseChooserProvider = Provider<PraiseChooser>((ref) => PraiseChooser());
