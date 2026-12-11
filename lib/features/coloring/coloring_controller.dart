import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:smart_kids_doodle/core/artwork/artwork_providers.dart';
import 'package:smart_kids_doodle/core/artwork/artwork_repository.dart';
import 'package:smart_kids_doodle/core/audio/audio_providers.dart';
import 'package:smart_kids_doodle/core/coloring/coloring_document.dart';
import 'package:smart_kids_doodle/core/coloring/finished_picture.dart';
import 'package:smart_kids_doodle/core/coloring/mixing.dart';
import 'package:smart_kids_doodle/core/coloring/page_geometry.dart';
import 'package:smart_kids_doodle/core/coloring/page_painter.dart';
import 'package:smart_kids_doodle/core/coloring/palette.dart';
import 'package:smart_kids_doodle/core/coloring/reveal_mask.dart';
import 'package:smart_kids_doodle/core/coloring/sticker_gesture.dart';
import 'package:smart_kids_doodle/core/content/content_providers.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/progress/progress_providers.dart';
import 'package:smart_kids_doodle/core/shapes/shape_paths.dart';
import 'package:smart_kids_doodle/features/coloring/coloring_state.dart';
import 'package:smart_kids_doodle/features/reward/save_completion.dart';

part 'coloring_controller.g.dart';

/// Coloring for one page: tap fill (FR-COL-01/07/09) and a brush that stays
/// inside the region where the stroke started (FR-COL-02). Work is
/// autosaved (3 s after the last change, on leaving and on app pause) and
/// resumed the next time the page opens. Filling every region, or tapping
/// done once something is painted, saves the Color step and moves on to the
/// reward.
@riverpod
class ColoringController extends _$ColoringController {
  static const autosaveDelay = Duration(seconds: 3);

  /// Brush width as a fraction of the page's shorter side.
  static const brushWidthFraction = 0.045;

  /// Pointer moves shorter than this (canvas dp) add no point.
  static const minPointStep = 2.0;

  /// Swatches after the 12 kid colours (fill only, FR-COL-07).
  static const rainbowIndex = 12;
  static const glitterIndex = 13;
  static const glitterColor = Color(0xFFFFC107);

  /// The mixing pot's colour (FR-COL-08).
  static const mixedIndex = 14;

  /// The pattern swatch (FR-COL-06): the chosen pattern in the last plain
  /// colour; fill only.
  static const patternIndex = 15;

  final _random = math.Random();
  int _lastPlain = 0;

  int? _livePointer;
  PaintStroke? _live;

  /// The stroke the finger is drawing now, painted on top until it lifts.
  PaintStroke? get liveStroke => _live;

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

  List<Color> _numberColors = const [];
  Map<String, int> _targets = const {};
  Map<String, LabelSpot> _labelSpots = const {};

  /// Colour by number: the page palette, numbered from 1 on screen.
  List<Color> get numberColors => _numberColors;

  /// Region id → index into [numberColors].
  Map<String, int> get targets => _targets;

  /// Where each region shows its number.
  Map<String, LabelSpot> get labelSpots => _labelSpots;

  Map<String, Fill> _revealFills = const {};
  ColoringDocument _revealPicture = const ColoringDocument();
  RevealMask? _reveal;
  RevealMask? _revealed;

  /// Magic reveal: the finished picture under the cover (each region in its
  /// colour-by-number colour, or a kid colour where the page has none).
  ColoringDocument get revealPicture => _revealPicture;

  /// The cover being rubbed away; null outside magic reveal.
  RevealMask? get reveal => _reveal;

  /// The cover that was just rubbed away, fading out.
  RevealMask? get revealed => _revealed;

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
        _numberColors = [
          for (final hex in page.palette)
            parseHexColor(hex) ?? const Color(0xFF9E9E9E),
        ];
        _targets = {
          for (final r in page.regions)
            if (r.targetColor case final t?
                when t >= 0 && t < _numberColors.length)
              r.id: t,
        };
        _labelSpots = _geometry!.labelSpots();
        _revealPicture = finishedPicture(page, _geometry!);
        _revealFills = _revealPicture.fills;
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
    // Say what to do on entry, after the build (UX audit 2026-12, FR-COL-01).
    if (_session != null) {
      unawaited(
        Future.microtask(() {
          if (ref.mounted) _sayTool(ColoringTool.fill);
        }),
      );
    }
    return ColoringViewState(ready: _session != null);
  }

  /// Says how to use [tool] (`prompt.color.<tool>` in the voice pack): on
  /// entry for fill and whenever the child picks another tool, so a child
  /// who cannot read knows that the magic wand rubs and a sticker sticks.
  void _sayTool(ColoringTool tool) =>
      unawaited(ref.read(voiceProvider).line('prompt.color.${tool.name}'));

  Future<void> _restore() async {
    final saved = await _artwork!.loadColoring(_profileId!, pageId);
    // Skip if the child already started colouring or left the page.
    if (saved == null || !ref.mounted || _dirty) return;
    final s = _session!;
    s.document = saved.onlyRegions(s.regionIds);
    _saved = s.isComplete; // a finished page does not reward again
    repaint.value++;
    state = state.copyWith(complete: s.isComplete, canFinish: _canFinish);
  }

  bool get _canFinish =>
      cardId != null && !_saved && !(_session?.document.isEmpty ?? true);

  void layout(Size size) => _size = size;

  /// Picks a swatch. While the pot is open a plain colour goes into the pot
  /// instead; the second one makes the mix (FR-COL-08).
  void selectColor(int index) {
    if (index < 0 || index > patternIndex) return;
    if (index == mixedIndex && state.mixed == null) return;
    if (state.mixing && index < kidPalette.length) {
      _addToPot(kidPalette[index]);
      return;
    }
    if (index < kidPalette.length || index == mixedIndex) _lastPlain = index;
    // Tapping the chosen pattern again moves to the next one.
    const patterns = PatternKind.values;
    final pattern = index == patternIndex && state.selectedColor == patternIndex
        ? patterns[(state.pattern.index + 1) % patterns.length]
        : state.pattern;
    state = state.copyWith(
      selectedColor: index,
      mixing: false,
      pot: const [],
      pattern: pattern,
    );
    final name = switch (index) {
      rainbowIndex => 'Rainbow',
      glitterIndex => 'Glitter',
      mixedIndex => _mixedName,
      patternIndex => _patternNames[pattern]!,
      _ => kidPalette[index].name,
    };
    unawaited(ref.read(voiceProvider).word(name));
  }

  /// The pot: opens it for a new mix, or (holding a mix that is not the
  /// chosen colour) picks the mix.
  void tapPot() {
    if (!state.mixing &&
        state.mixed != null &&
        state.selectedColor != mixedIndex) {
      selectColor(mixedIndex);
      return;
    }
    state = state.copyWith(mixing: !state.mixing, pot: const []);
  }

  void _addToPot(PaletteColor c) {
    final pot = [...state.pot, c.color];
    if (pot.length < 2) {
      state = state.copyWith(pot: pot);
      unawaited(ref.read(voiceProvider).word(c.name));
      return;
    }
    final mix = mixColors(pot[0], pot[1]);
    _mixedName = mix.name;
    _lastPlain = mixedIndex;
    state = state.copyWith(
      mixing: false,
      pot: const [],
      mixed: mix.color,
      selectedColor: mixedIndex,
    );
    unawaited(ref.read(voiceProvider).word(mix.name));
  }

  String _mixedName = '';

  static const Map<PatternKind, String> _patternNames = {
    PatternKind.stripes: 'Stripes',
    PatternKind.dots: 'Dots',
    PatternKind.checks: 'Checks',
    PatternKind.waves: 'Waves',
  };

  /// The colour the pattern swatch paints with: the last plain colour.
  Color get patternColor => _plainColor(_lastPlain);

  /// A plain colour: one of the 12 or the pot's mix.
  Color _plainColor(int index) => index == mixedIndex
      ? state.mixed ?? kidPalette.first.color
      : kidPalette[index].color;

  Fill _fillFor(int index) => switch (index) {
    rainbowIndex => const RainbowFill(),
    glitterIndex => GlitterFill(glitterColor, _random.nextInt(1 << 30)),
    patternIndex => PatternFill(patternColor, state.pattern),
    _ => SolidFill(_plainColor(index)),
  };

  /// Colour by number: picks a numbered colour of the page palette.
  void selectNumber(int index) {
    if (index < 0 || index >= _numberColors.length) return;
    state = state.copyWith(selectedNumber: index, hintNumber: null);
    unawaited(ref.read(voiceProvider).word(colorName(_numberColors[index])));
  }

  /// A tap at [canvasPoint] fills the region under it with the chosen
  /// colour. In colour by number only the region's own number fills it; a
  /// wrong one wiggles the region's number, glows the right swatch and says
  /// its colour (never an error).
  void tap(Offset canvasPoint) {
    final g = _geometry;
    final s = _session;
    final size = _size;
    if (g == null || s == null || size == null) return;
    final p = g.fit(size).toPage(canvasPoint);
    final id = g.hit(p);
    if (id == null) return;
    if (!_clock.isRunning) _clock.start();
    if (state.tool != ColoringTool.numbers) {
      _fillWithRipple(s, id, p, _fillFor(state.selectedColor));
      return;
    }
    final target = _targets[id];
    if (target == null || target == state.selectedNumber) {
      final color = _numberColors[target ?? state.selectedNumber];
      state = state.copyWith(hintNumber: null);
      _fillWithRipple(s, id, p, SolidFill(color));
      return;
    }
    state = state.copyWith(
      hintNumber: target,
      wrongRegion: id,
      wrongCount: state.wrongCount + 1,
    );
    unawaited(ref.read(voiceProvider).word(colorName(_numberColors[target])));
  }

  /// Fills and starts the ripple from where the finger touched (FR-COL-01).
  void _fillWithRipple(ColoringSession s, String id, Offset at, Fill fill) {
    final previous = s.document.fills[id];
    if (!s.fill(id, fill)) return;
    _ripple = (regionId: id, center: at, previous: previous);
    state = state.copyWith(rippleCount: state.rippleCount + 1);
    _changed();
  }

  Ripple? _ripple;

  /// The last fill's ripple; the screen plays it when `rippleCount` ticks.
  Ripple? get ripple => _ripple;

  /// Whether [regionId] already has its colour-by-number colour (its number
  /// is then hidden).
  bool isNumberDone(String regionId) {
    final target = _targets[regionId];
    if (target == null) return true;
    return _session?.document.fills[regionId] ==
        SolidFill(_numberColors[target]);
  }

  void selectTool(ColoringTool tool) {
    if (tool == state.tool) return;
    _endStroke();
    // Magic reveal starts with a fresh cover; leaving it drops the cover.
    _reveal = tool == ColoringTool.reveal && _geometry != null
        ? RevealMask(_geometry!)
        : null;
    _revealed = null;
    repaint.value++;
    // Rainbow, glitter and patterns are fills only: a brush takes the last
    // plain colour, and the ring moves back to it.
    final plain = tool == ColoringTool.brush || tool == ColoringTool.paint;
    state = state.copyWith(
      tool: tool,
      mixing: false,
      pot: const [],
      selectedColor:
          plain &&
              (state.selectedColor == rainbowIndex ||
                  state.selectedColor == glitterIndex ||
                  state.selectedColor == patternIndex)
          ? _lastPlain
          : state.selectedColor,
    );
    _sayTool(tool);
  }

  /// A finger goes down on the page: fills in fill mode; in brush mode
  /// starts a stroke clipped to the region under it; in free paint starts a
  /// stroke anywhere on the page. A second finger is ignored while one is
  /// drawing.
  void pointerDown(int pointer, Offset canvasPoint) {
    if (state.tool == ColoringTool.fill || state.tool == ColoringTool.numbers) {
      tap(canvasPoint);
      return;
    }
    if (state.tool == ColoringTool.stickers) {
      _stickerDown(pointer, canvasPoint);
      return;
    }
    final g = _geometry;
    final size = _size;
    if (g == null || size == null || _livePointer != null) return;
    final p = g.fit(size).toPage(canvasPoint);
    if (_reveal case final mask?) {
      if (!(Offset.zero & g.pageSize).contains(p)) return;
      if (!_clock.isRunning) _clock.start();
      _livePointer = pointer;
      mask.start(p);
      _rubbed();
      return;
    }
    String? id;
    if (state.tool == ColoringTool.brush) {
      id = g.hit(p);
      if (id == null) return;
    } else if (!(Offset.zero & g.pageSize).contains(p)) {
      return;
    }
    if (!_clock.isRunning) _clock.start();
    _livePointer = pointer;
    _live = PaintStroke(
      regionId: id,
      color: _plainColor(state.selectedColor),
      width: g.pageSize.shortestSide * brushWidthFraction,
      points: [p],
    );
    repaint.value++;
  }

  void pointerMove(int pointer, Offset canvasPoint) {
    final g = _geometry;
    final size = _size;
    if (_sticker case final gesture? when gesture.has(pointer)) {
      if (g == null || size == null) return;
      gesture.move(pointer, g.fit(size).toPage(canvasPoint));
      repaint.value++;
      return;
    }
    if (_reveal case final mask? when pointer == _livePointer) {
      if (g == null || size == null || mask.rubs.isEmpty) return;
      final fit = g.fit(size);
      final p = fit.toPage(canvasPoint);
      if ((p - mask.rubs.last.last).distance * fit.scale < minPointStep) {
        return;
      }
      mask.extend(p);
      _rubbed();
      return;
    }
    final live = _live;
    if (pointer != _livePointer || live == null || g == null || size == null) {
      return;
    }
    final fit = g.fit(size);
    final p = fit.toPage(canvasPoint);
    if ((p - live.points.last).distance * fit.scale < minPointStep) return;
    live.points.add(p);
    repaint.value++;
  }

  /// Lifting (or a cancelled pointer) keeps what was drawn.
  void pointerUp(int pointer) {
    if (_sticker case final gesture? when gesture.has(pointer)) {
      gesture.remove(pointer);
      if (!gesture.isActive) _endSticker();
      return;
    }
    if (pointer == _livePointer) _endStroke();
  }

  /// Sticker size when placed, and its limits, as fractions of the page's
  /// shorter side.
  static const stickerSizeFraction = 0.2;
  static const stickerMinFraction = 0.06;
  static const stickerMaxFraction = 0.7;

  StickerGesture? _sticker;

  /// Index of the sticker being moved; null while a new one is held.
  int? _stickerIndex;

  /// The stickers to paint: the document's, with the one under the fingers
  /// where it is now; null when no sticker is held.
  List<StickerPlacement>? get liveStickers {
    final gesture = _sticker;
    final s = _session;
    if (gesture == null || s == null) return null;
    final index = _stickerIndex;
    return index == null
        ? [...s.document.stickers, gesture.sticker]
        : ([...s.document.stickers]..[index] = gesture.sticker);
  }

  /// Sticker tool: a finger on a sticker picks it up; anywhere else on the
  /// page puts down the chosen sticker, held so the same touch can drag it.
  /// A second finger anywhere joins the gesture to pinch and turn it.
  void _stickerDown(int pointer, Offset canvasPoint) {
    final g = _geometry;
    final s = _session;
    final size = _size;
    if (g == null || s == null || size == null) return;
    final p = g.fit(size).toPage(canvasPoint);
    if (_sticker case final gesture?) {
      gesture.add(pointer, p);
      return;
    }
    final side = g.pageSize.shortestSide;
    final stickers = s.document.stickers;
    int? hit;
    for (var i = stickers.length - 1; i >= 0; i--) {
      if ((stickers[i].center - p).distance <= stickers[i].size * 0.55) {
        hit = i;
        break;
      }
    }
    if (hit == null && !(Offset.zero & g.pageSize).contains(p)) return;
    if (!_clock.isRunning) _clock.start();
    _stickerIndex = hit;
    _sticker = StickerGesture(
      hit != null
          ? stickers[hit]
          : StickerPlacement(
              shape: stickerShapes[state.selectedSticker],
              center: p,
              size: side * stickerSizeFraction,
            ),
      minSize: side * stickerMinFraction,
      maxSize: side * stickerMaxFraction,
    )..add(pointer, p);
    repaint.value++;
  }

  /// The last finger lifted (or the tool changed): a sticker let go off the
  /// page is taken away; otherwise the move is one undo step.
  void _endSticker() {
    final gesture = _sticker;
    final s = _session;
    final g = _geometry;
    final index = _stickerIndex;
    _sticker = null;
    _stickerIndex = null;
    if (gesture == null || s == null || g == null) return;
    final placed = gesture.sticker;
    final onPage = (Offset.zero & g.pageSize).contains(placed.center);
    final changed = switch ((index, onPage)) {
      (null, true) => s.placeSticker(placed),
      (null, false) => false,
      (final i?, true) => s.updateSticker(i, placed),
      (final i?, false) => s.removeSticker(i),
    };
    if (changed) {
      _changed();
    } else {
      repaint.value++;
    }
  }

  /// Picks the sticker the sticker tool puts down, and says its name.
  void selectSticker(int index) {
    if (index < 0 || index >= stickerShapes.length) return;
    state = state.copyWith(selectedSticker: index);
    final name = stickerShapes[index];
    unawaited(
      ref
          .read(voiceProvider)
          .word('${name[0].toUpperCase()}${name.substring(1)}'),
    );
  }

  /// After each rub: once enough is uncovered the picture becomes the page
  /// (undoable), the cover fades and the fill tool comes back. A page with a
  /// card then finishes like any filled page.
  void _rubbed() {
    final mask = _reveal;
    if (mask == null) return;
    if (!mask.isDone) {
      repaint.value++;
      return;
    }
    _reveal = null;
    _revealed = mask;
    _livePointer = null;
    _session?.reveal(_revealFills);
    state = state.copyWith(
      tool: ColoringTool.fill,
      revealCount: state.revealCount + 1,
    );
    _changed();
  }

  void _endStroke() {
    if (_sticker != null) _endSticker();
    final live = _live;
    _live = null;
    _livePointer = null;
    if (live == null) return;
    if (_session?.addStroke(live) ?? false) {
      _changed();
    } else {
      repaint.value++;
    }
  }

  /// The done button: saves the Color step for a page that was painted
  /// rather than filled region by region.
  void finish() {
    _endStroke();
    if (!_canFinish) return;
    _saved = true;
    _clock.stop();
    state = state.copyWith(canFinish: false);
    unawaited(_finish());
  }

  void undo() {
    _endStroke();
    if (_session?.undo() ?? false) _changed();
  }

  void clear() {
    _endStroke();
    _session?.clear();
    _changed();
  }

  /// Saves immediately (app going to the background, leaving the screen).
  Future<void> saveNow() => _flush();

  void _changed() {
    final s = _session!;
    repaint.value++;
    _dirty = true;
    _debounce?.cancel();
    _debounce = Timer(autosaveDelay, () => unawaited(_flush()));
    if (s.isComplete && !_saved && cardId != null) {
      _saved = true;
      _clock.stop();
      unawaited(_finish());
    }
    state = state.copyWith(
      canUndo: s.canUndo,
      complete: s.isComplete,
      canFinish: _canFinish,
    );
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

/// Where a fill's ripple starts (page units) and what it covers.
typedef Ripple = ({String regionId, Offset center, Fill? previous});
