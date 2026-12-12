import 'dart:async';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:smart_kids_doodle/core/artwork/artwork_providers.dart';
import 'package:smart_kids_doodle/core/artwork/artwork_repository.dart';
import 'package:smart_kids_doodle/core/audio/audio_providers.dart';
import 'package:smart_kids_doodle/core/coloring/palette.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/drawing/draw_stroke.dart';
import 'package:smart_kids_doodle/core/drawing/drawing_session.dart';
import 'package:smart_kids_doodle/core/drawing/drawing_thumbnailer.dart';
import 'package:smart_kids_doodle/core/drawing/replay_player.dart';
import 'package:smart_kids_doodle/core/progress/progress_providers.dart';
import 'package:smart_kids_doodle/features/drawing/drawing_state.dart';

part 'drawing_controller.g.dart';

/// Brush sizes as a fraction of the canvas width: small, medium, large.
const drawingSizes = [0.012, 0.025, 0.045];

/// The id that opens a new drawing.
const newDrawing = 'new';

/// Owns one drawing: pointer handling, tools, undo/redo, replay and
/// autosave (FR-DRW-01..06). Strokes repaint through [repaint]; [state]
/// only changes on coarse events.
@riverpod
class DrawingController extends _$DrawingController {
  static const autosaveDelay = Duration(seconds: 3);
  static const replayHold = Duration(milliseconds: 600);

  late DrawingSession _session;
  late final String _id;
  String? _profileId;
  ArtworkRepository? _artwork;
  Timer? _debounce;
  Timer? _replayTimer;
  ReplayPlayer? _replay;
  final _replayClock = Stopwatch();
  bool _dirty = false;
  bool _everSaved = false;
  int? _pointer;
  double _width = 0;
  final _thumbnailer = DrawingThumbnailer();

  /// Set by the screen: a new handle to its baked stroke image if that
  /// shows exactly the given drawing, else null. The saved thumbnail is
  /// scaled down from it instead of redrawing every stroke (ADR-064).
  Image? Function(DrawingDocument document)? bakedImage;

  /// Painter repaint trigger; ticks on every accepted pointer event.
  final repaint = ValueNotifier<int>(0);

  DrawingSession get session => _session;

  /// While replaying, the strokes visible right now; otherwise null.
  List<DrawStroke>? get replayStrokes =>
      _replay?.strokesAt(_replayClock.elapsed);

  @override
  DrawingViewState build(String artworkId) {
    _session = DrawingSession();
    _artwork = ref.read(artworkRepositoryProvider);
    _profileId = ref.read(activeProfileProvider).value?.id;
    _id = artworkId == newDrawing
        ? ArtworkRepository.newDrawingId(_profileId ?? 'none')
        : artworkId;
    ref.onDispose(() {
      _debounce?.cancel();
      _replayTimer?.cancel();
      // Leaving the page: write out anything not yet saved.
      if (_dirty) unawaited(_flush());
      repaint.dispose();
    });
    if (artworkId != newDrawing && _profileId != null) unawaited(_restore());
    // A blank pad says what it is for (UX audit 2026-12, FR-DRW-01).
    if (artworkId == newDrawing) {
      unawaited(
        Future.microtask(() {
          if (ref.mounted)
            unawaited(ref.read(voiceProvider).line('prompt.draw'));
        }),
      );
    }
    return _viewState();
  }

  DrawingViewState _viewState({bool? replaying}) => DrawingViewState(
    ready: true,
    brush: _session.brush,
    color: _session.color,
    sizeIndex: drawingSizes.indexOf(_session.width).clamp(0, 2),
    shape: _session.shape,
    mirror: _session.mirror,
    background: _session.background,
    canUndo: _session.canUndo,
    canRedo: _session.canRedo,
    isEmpty: _session.isEmpty,
    replaying: replaying ?? _replay != null,
    aspect: _session.aspect,
  );

  Future<void> _restore() async {
    final doc = await _artwork!.loadDrawing(_id);
    if (doc == null || !ref.mounted || _dirty || !_session.isEmpty) return;
    // Continue from the saved strokes, keeping the tool choices.
    final old = _session;
    _session = DrawingSession(document: doc)
      ..brush = old.brush
      ..color = old.color
      ..width = old.width
      ..shape = old.shape
      ..mirror = old.mirror;
    _everSaved = true;
    repaint.value++;
    state = _viewState();
  }

  /// Given the space the screen has for the canvas (logical px), returns the
  /// canvas size: the drawing's aspect fitted (centred, never stretched or
  /// cropped) into [area]. While nothing is drawn the drawing takes the
  /// shape of [area] itself, so a new drawing fills the space it is started
  /// in (ADR-066). Called during layout; changes no Riverpod state.
  Size fitCanvas(Size area) {
    if (area.width > 0 && area.height > 0) {
      _session.adoptAspect(area.width / area.height);
    }
    final size = fitDrawingCanvas(_session.aspect, area);
    _width = size.width;
    return size;
  }

  // ---- Pointer events --------------------------------------------------

  void pointerDown(int pointer, Offset local, {double? pressure}) {
    if (_width <= 0 || state.replaying || _pointer != null) return; // 1 finger
    _pointer = pointer;
    final s = _session..start(local / _width, pressure: pressure);
    if (s.brush == BrushType.stamp) {
      // The shape's name is spoken when it is dropped (FR-DRW-03).
      unawaited(ref.read(voiceProvider).word(s.shape));
    }
    repaint.value++;
  }

  void pointerMove(int pointer, Offset local, {double? pressure}) {
    if (pointer != _pointer) return;
    _session.extend(local / _width, pressure: pressure);
    repaint.value++;
  }

  void pointerUp(int pointer) {
    if (pointer != _pointer) return;
    _pointer = null;
    _session.end();
    _changed();
  }

  void pointerCancel(int pointer) {
    if (pointer != _pointer) return;
    _pointer = null;
    _session.cancel();
    repaint.value++;
  }

  // ---- Tools -----------------------------------------------------------

  /// Says a tool choice by its voice-pack key (`draw.*`, ADR-071); a
  /// missing line is silent.
  void _say(String key) => unawaited(ref.read(voiceProvider).line(key));

  /// Picks a brush and says its name.
  void setBrush(BrushType b) {
    if (!drawingBrushes.contains(b)) return;
    _session.brush = b;
    _say('draw.brush.${b.name}');
    state = _viewState();
  }

  /// Picks a palette colour and says its name.
  void setColor(int index) {
    final c = kidPalette[index];
    _session.color = c.color.toARGB32();
    unawaited(ref.read(voiceProvider).word(c.name));
    state = _viewState();
  }

  /// Picks a brush size and says it (small, medium, big).
  void setSize(int index) {
    final i = index.clamp(0, 2);
    _session.width = drawingSizes[i];
    _say('draw.size.$i');
    state = _viewState();
  }

  /// Picks a stamp shape (and the stamp brush) and says the shape.
  void setShape(String shape) {
    unawaited(ref.read(voiceProvider).word(shape));
    _session
      ..shape = shape
      ..brush = BrushType.stamp;
    state = _viewState();
  }

  void toggleMirror() {
    _session.mirror = !_session.mirror;
    _say(_session.mirror ? 'draw.mirror.on' : 'draw.mirror.off');
    state = _viewState();
  }

  /// Switching keeps every stroke (FR-DRW-04).
  void setBackground(String id) {
    _session.setBackground(id);
    _say('draw.background.$id');
    _changed();
  }

  void undo() {
    _session.undo();
    _changed();
  }

  void redo() {
    _session.redo();
    _changed();
  }

  void clear() {
    _session.clear();
    _changed();
  }

  // ---- Replay ----------------------------------------------------------

  /// Replays the drawing in its original order at 2x (FR-DRW-05).
  void startReplay() {
    final s = _session;
    if (s.strokes.isEmpty || s.isDrawing || state.replaying) return;
    _replay = ReplayPlayer(s.document);
    _replayClock
      ..reset()
      ..start();
    _replayTimer?.cancel();
    _replayTimer = Timer.periodic(const Duration(milliseconds: 16), (_) {
      repaint.value++;
      if (_replayClock.elapsed > _replay!.duration + replayHold) stopReplay();
    });
    state = _viewState(replaying: true);
  }

  void stopReplay() {
    _replayTimer?.cancel();
    _replayTimer = null;
    _replay = null;
    _replayClock.stop();
    repaint.value++;
    state = _viewState(replaying: false);
  }

  // ---- Saving ----------------------------------------------------------

  /// Saves immediately (app going to the background, leaving the screen).
  Future<void> saveNow() => _flush();

  void _changed() {
    repaint.value++;
    state = _viewState();
    _dirty = true;
    _debounce?.cancel();
    _debounce = Timer(autosaveDelay, () => unawaited(_flush()));
  }

  Future<void> _flush() async {
    final repo = _artwork;
    final profileId = _profileId;
    if (!_dirty || repo == null || profileId == null) return;
    _dirty = false;
    _debounce?.cancel();
    final s = _session;
    try {
      if (s.isEmpty) {
        // A drawing the child emptied is removed; an untouched one is never
        // created.
        if (_everSaved) await repo.delete(_id);
        _everSaved = false;
      } else {
        final doc = s.document;
        // The baked image is taken before the first await, so a save
        // started while the screen closes still gets it.
        final thumb = await _thumbnailer.thumbnail(
          doc,
          baked: bakedImage?.call(doc),
        );
        await repo.saveDrawing(
          profileId: profileId,
          id: _id,
          document: doc,
          thumbPng: thumb,
        );
        _everSaved = true;
      }
    } on Object catch (e) {
      debugPrint('Saving drawing failed (will retry on next change): $e');
      _dirty = true;
      return;
    }
    if (ref.mounted) ref.invalidate(galleryProvider);
  }
}
