import 'dart:async';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:smart_kids_doodle/core/artwork/artwork_providers.dart';
import 'package:smart_kids_doodle/core/artwork/artwork_repository.dart';
import 'package:smart_kids_doodle/core/audio/audio_providers.dart';
import 'package:smart_kids_doodle/core/coloring/coloring_document.dart';
import 'package:smart_kids_doodle/core/coloring/page_geometry.dart';
import 'package:smart_kids_doodle/core/coloring/page_painter.dart';
import 'package:smart_kids_doodle/core/coloring/palette.dart';
import 'package:smart_kids_doodle/core/content/content_providers.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/progress/progress_providers.dart';
import 'package:smart_kids_doodle/features/coloring/coloring_state.dart';
import 'package:smart_kids_doodle/features/reward/save_completion.dart';

part 'coloring_controller.g.dart';

/// Tap-to-fill coloring for one page (FR-COL-01/07/09). Work is autosaved
/// (3 s after the last change, on leaving and on app pause) and resumed the
/// next time the page opens. Completing every region saves the Color step
/// and moves on to the reward.
@riverpod
class ColoringController extends _$ColoringController {
  static const autosaveDelay = Duration(seconds: 3);

  PageGeometry? _geometry;
  ColoringSession? _session;
  Size? _size;
  final _clock = Stopwatch();
  bool _saved = false;

  Timer? _debounce;
  bool _dirty = false;
  String? _profileId;
  ArtworkRepository? _artwork;

  /// Painter repaint trigger; ticks on every change to the fills.
  final repaint = ValueNotifier<int>(0);

  PageGeometry? get geometry => _geometry;
  ColoringSession? get session => _session;

  @override
  ColoringViewState build(String pageId, String? cardId) {
    ref.onDispose(() {
      _debounce?.cancel();
      // Leaving the page: write out anything not yet saved.
      if (_dirty) unawaited(_flush());
      repaint.dispose();
    });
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
    _artwork = ref.read(artworkRepositoryProvider);
    _profileId = ref.read(activeProfileProvider).value?.id;
    if (_session != null && _profileId != null) unawaited(_restore());
    return ColoringViewState(ready: _session != null);
  }

  Future<void> _restore() async {
    final saved = await _artwork!.loadColoring(_profileId!, pageId);
    // Skip if the child already started colouring or left the page.
    if (saved == null || !ref.mounted || _dirty) return;
    final s = _session!;
    s.document = ColoringDocument({
      for (final e in saved.fills.entries)
        if (s.regionIds.contains(e.key)) e.key: e.value,
    });
    _saved = s.isComplete; // a finished page does not reward again
    repaint.value++;
    state = state.copyWith(complete: s.isComplete);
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
    if (g == null || s == null || size == null) return;
    final id = g.hit(g.fit(size).toPage(canvasPoint));
    if (id == null) return;
    if (!_clock.isRunning) _clock.start();
    if (s.fill(id, SolidFill(kidPalette[state.selectedColor].color))) {
      _changed();
    }
  }

  void undo() {
    if (_session?.undo() ?? false) _changed();
  }

  void clear() {
    _session?.clear();
    _changed();
  }

  /// Saves immediately (app going to the background, leaving the screen).
  Future<void> saveNow() => _flush();

  void _changed() {
    final s = _session!;
    repaint.value++;
    state = state.copyWith(canUndo: s.canUndo, complete: s.isComplete);
    _dirty = true;
    _debounce?.cancel();
    _debounce = Timer(autosaveDelay, () => unawaited(_flush()));
    if (s.isComplete && !_saved && cardId != null) {
      _saved = true;
      _clock.stop();
      unawaited(_finish());
    }
  }

  Future<void> _finish() async {
    // Save the art first so the gallery has it by the time the reward shows.
    await _flush();
    if (!ref.mounted) return;
    // Tap-fill has no accuracy to score, so finishing earns full stars.
    await saveCompletion(
      ref,
      cardId: cardId!,
      step: StepType.color,
      activity: ActivityType.coloring,
      stars: 3,
      durationSec: _clock.elapsed.inSeconds,
    );
  }

  Future<void> _flush() async {
    final s = _session;
    final g = _geometry;
    final repo = _artwork;
    final profileId = _profileId;
    if (!_dirty ||
        s == null ||
        g == null ||
        repo == null ||
        profileId == null) {
      return;
    }
    _dirty = false;
    _debounce?.cancel();
    final doc = s.document;
    try {
      final thumb = await renderPagePng(g, doc);
      await repo.saveColoring(
        profileId: profileId,
        pageId: pageId,
        document: doc,
        thumbPng: thumb,
      );
    } on Object catch (e) {
      debugPrint('Saving artwork failed (will retry on next change): $e');
      _dirty = true;
      return;
    }
    if (ref.mounted) ref.invalidate(galleryProvider);
  }
}
