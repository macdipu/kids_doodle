import 'dart:async';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:smart_kids_doodle/core/audio/audio_providers.dart';
import 'package:smart_kids_doodle/core/coloring/coloring_document.dart';
import 'package:smart_kids_doodle/core/coloring/page_geometry.dart';
import 'package:smart_kids_doodle/core/coloring/palette.dart';
import 'package:smart_kids_doodle/core/content/content_providers.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/features/coloring/coloring_state.dart';
import 'package:smart_kids_doodle/features/reward/save_completion.dart';

part 'coloring_controller.g.dart';

/// Tap-to-fill coloring for one page (FR-COL-01/07/09). Completing every
/// region saves the Color step and moves on to the reward.
@riverpod
class ColoringController extends _$ColoringController {
  PageGeometry? _geometry;
  ColoringSession? _session;
  Size? _size;
  final _clock = Stopwatch();
  bool _saved = false;

  /// Painter repaint trigger; ticks on every change to the fills.
  final repaint = ValueNotifier<int>(0);

  PageGeometry? get geometry => _geometry;
  ColoringSession? get session => _session;

  @override
  ColoringViewState build(String pageId, String? cardId) {
    ref.onDispose(repaint.dispose);
    final page = ref.read(contentRepositoryProvider).value?.page(pageId);
    if (page != null) {
      try {
        _geometry = PageGeometry.fromPage(page);
        _session = ColoringSession(
          regionIds: [for (final r in _geometry!.regions) r.id],
        );
      } on FormatException catch (e) {
        debugPrint('Page $pageId is invalid (hidden): $e');
      }
    }
    return ColoringViewState(ready: _session != null);
  }

  void layout(Size size) => _size = size;

  void selectColor(int index) {
    if (index < 0 || index >= kidPalette.length) return;
    state = state.copyWith(selectedColor: index);
    unawaited(ref.read(audioServiceProvider).speak(kidPalette[index].name));
  }

  /// A tap at [canvasPoint] fills the region under it with the chosen colour.
  void tap(Offset canvasPoint) {
    final g = _geometry;
    final s = _session;
    final size = _size;
    if (g == null || s == null || size == null || s.isComplete) return;
    final id = g.hit(g.fit(size).toPage(canvasPoint));
    if (id == null) return;
    if (!_clock.isRunning) _clock.start();
    if (s.fill(id, SolidFill(kidPalette[state.selectedColor].color))) {
      _sync();
    }
  }

  void undo() {
    if (_session?.undo() ?? false) _sync();
  }

  void clear() {
    _session?.clear();
    _sync();
  }

  void _sync() {
    final s = _session!;
    repaint.value++;
    state = state.copyWith(canUndo: s.canUndo, complete: s.isComplete);
    if (s.isComplete && !_saved && cardId != null) {
      _saved = true;
      _clock.stop();
      // Tap-fill has no accuracy to score, so finishing earns full stars.
      unawaited(
        saveCompletion(
          ref,
          cardId: cardId!,
          step: StepType.color,
          activity: ActivityType.coloring,
          stars: 3,
          durationSec: _clock.elapsed.inSeconds,
        ),
      );
    }
  }
}
