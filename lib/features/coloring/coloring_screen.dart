import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/coloring/coloring_document.dart';
import 'package:smart_kids_doodle/core/coloring/page_painter.dart';
import 'package:smart_kids_doodle/core/coloring/palette.dart';
import 'package:smart_kids_doodle/core/progress/age_providers.dart';
import 'package:smart_kids_doodle/core/progress/handedness.dart';
import 'package:smart_kids_doodle/core/shapes/shape_paths.dart';
import 'package:smart_kids_doodle/core/widgets/bobbing.dart';
import 'package:smart_kids_doodle/core/widgets/game_board.dart';
import 'package:smart_kids_doodle/core/widgets/game_button.dart';
import 'package:smart_kids_doodle/core/widgets/game_colors.dart';
import 'package:smart_kids_doodle/core/widgets/game_scene.dart';
import 'package:smart_kids_doodle/core/widgets/home_button.dart';
import 'package:smart_kids_doodle/features/coloring/coloring_controller.dart';
import 'package:smart_kids_doodle/features/coloring/coloring_state.dart';
import 'package:smart_kids_doodle/features/coloring/widgets/coloring_painter.dart';
import 'package:smart_kids_doodle/features/coloring/widgets/confirm_picture_dialog.dart';
import 'package:smart_kids_doodle/features/reward/reward_providers.dart';

const coloringCanvasKey = Key('coloring_canvas');

/// Color step: tap a swatch, tap a region. Icons only; colour names are
/// spoken when picked.
class ColoringScreen extends ConsumerStatefulWidget {
  const ColoringScreen({required this.pageId, this.cardId, super.key});

  final String pageId;
  final String? cardId;

  @override
  ConsumerState<ColoringScreen> createState() => _ColoringScreenState();
}

class _ColoringScreenState extends ConsumerState<ColoringScreen>
    with WidgetsBindingObserver, TickerProviderStateMixin {
  /// Colour by number: the wrong region's number wiggles once.
  late final _wiggle = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 500),
  );

  /// A fill spreads from the finger over 250 ms (FR-COL-01).
  late final _ripple = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 250),
  );

  /// Magic reveal: the last of the cover fades over 600 ms (FR-COL-05).
  late final _revealFade = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
  );

  /// Runs a decorative animation, or jumps to its end when animations are
  /// off (the platform setting or the child's reduce motion, FR-PAR-03).
  void _play(AnimationController c) {
    if (MediaQuery.disableAnimationsOf(context)) {
      c.value = 1;
    } else {
      c.forward(from: 0);
    }
  }

  String get pageId => widget.pageId;
  String? get cardId => widget.cardId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _wiggle.dispose();
    _ripple.dispose();
    _revealFade.dispose();
    super.dispose();
  }

  /// Numbers to show: colour by number only, regions not yet done.
  Map<String, RegionNumber> _numbers(ColoringController c) {
    if (ref.read(coloringControllerProvider(pageId, cardId)).tool !=
        ColoringTool.numbers) {
      return const {};
    }
    return {
      for (final e in c.targets.entries)
        if (!c.isNumberDone(e.key) && c.labelSpots[e.key] != null)
          e.key: RegionNumber(c.labelSpots[e.key]!, e.value + 1),
    };
  }

  /// Save when the app goes to the background (NFR-14).
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden) {
      unawaited(
        ref.read(coloringControllerProvider(pageId, cardId).notifier).saveNow(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = coloringControllerProvider(pageId, cardId);
    final state = ref.watch(provider);
    final controller = ref.read(provider.notifier);

    ref.listen(lastCompletionProvider, (_, next) {
      if (next != null && next.cardId == cardId) context.go('/reward');
    });
    ref.listen(
      provider.select((s) => s.wrongCount),
      (_, _) => _wiggle.forward(from: 0),
    );
    // With reduce motion a fill lands at once and the cover goes at once.
    ref.listen(provider.select((s) => s.rippleCount), (_, _) => _play(_ripple));
    ref.listen(
      provider.select((s) => s.revealCount),
      (_, _) => _play(_revealFade),
    );

    final geometry = controller.geometry;
    final session = controller.session;

    final size = MediaQuery.sizeOf(context);
    final landscape = size.width > size.height;
    final leftHanded = watchLeftHanded(ref);
    // 2–3 year olds see fewer choices at once (UX audit minor 10): no
    // brush or colour by number, 8 colours and no specials or pot.
    final age = ref.watch(ageRulesProvider);
    final simple = age.simpleColoring;
    final colourCount = math.min(age.coloringColors, kidPalette.length);
    final tools = [
      for (final (tool, icon) in [
        (ColoringTool.fill, Icons.format_color_fill_rounded),
        if (!simple) (ColoringTool.brush, Icons.brush_rounded),
        (ColoringTool.paint, Icons.gesture_rounded),
        if (!simple) (ColoringTool.numbers, Icons.onetwothree_rounded),
        (ColoringTool.reveal, Icons.auto_fix_high_rounded),
        (ColoringTool.stickers, Icons.emoji_emotions_rounded),
      ])
        _ToolButton(
          key: Key('tool_${tool.name}'),
          icon: icon,
          selected: state.tool == tool,
          onTap: () => controller.selectTool(tool),
        ),
    ];

    // The palette keeps the height of its fullest row set (fill: tools in
    // portrait, the colours, rainbow, glitter) whatever the tool, so the
    // picture never jumps when the tool changes.
    const swatch = 64.0;
    const gap = 6.0;
    final perRow = math.max(
      1,
      ((size.width - 48 + gap) / (swatch + gap)).floor(),
    );
    double heightFor(int items) =>
        (items / perRow).ceil() * (swatch + gap) - gap;
    // Fill mode is the fullest: the colours, rainbow, glitter, pattern and
    // the pot. In landscape the tools (and then the pot) stand in a side
    // column when it has the room; otherwise they join the palette.
    final colours = colourCount + (simple ? 0 : 3);
    final pots = simple ? 0 : 1;
    final sideHeight = size.height - 96 - 16;
    bool sideFits(int items, int paletteItems) =>
        landscape &&
        sideHeight - heightFor(paletteItems) >= items * (swatch + 8) - 8;
    final sideTools = sideFits(tools.length, colours + pots);
    final potInColumn =
        pots > 0 && sideTools && sideFits(tools.length + 1, colours);
    final paletteHeight = heightFor(
      (sideTools ? 0 : tools.length) + colours + (potInColumn ? 0 : pots),
    );

    // Magic reveal (FR-COL-05) uses no colours, and undo, clear and done
    // wait until the cover is gone.
    final revealing = state.tool == ColoringTool.reveal;
    final stickering = state.tool == ColoringTool.stickers;
    // The mixing pot (FR-COL-08): not in colour by number, which uses the
    // page's own colours, and not for 2–3.
    final showPot =
        !simple &&
        state.tool != ColoringTool.numbers &&
        !revealing &&
        !stickering;
    final pot = _PotSwatch(
      key: const Key('pot'),
      mixing: state.mixing,
      drop: state.pot.firstOrNull,
      mixed: state.mixed,
      selected:
          !state.mixing && state.selectedColor == ColoringController.mixedIndex,
      onTap: controller.tapPot,
    );

    final palette = Wrap(
      alignment: WrapAlignment.center,
      spacing: gap,
      runSpacing: gap,
      children: [
        if (!sideTools) ...tools,
        if (state.tool == ColoringTool.numbers)
          for (var i = 0; i < controller.numberColors.length; i++)
            _NumberSwatch(
              key: Key('number_swatch_$i'),
              number: i + 1,
              color: controller.numberColors[i],
              selected: i == state.selectedNumber,
              hinted: i == state.hintNumber,
              onTap: () => controller.selectNumber(i),
            )
        // Magic reveal needs no colours: only the tools stay.
        else if (stickering)
          for (var i = 0; i < stickerShapes.length; i++)
            _StickerSwatch(
              key: Key('sticker_$i'),
              shape: stickerShapes[i],
              selected: i == state.selectedSticker,
              onTap: () => controller.selectSticker(i),
            )
        else if (!revealing)
          for (var i = 0; i < colourCount; i++)
            GestureDetector(
              key: Key('swatch_$i'),
              onTap: () => controller.selectColor(i),
              child: AnimatedScale(
                scale: i == state.selectedColor ? 1 : 0.86,
                duration: const Duration(milliseconds: 120),
                child: Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: kidPalette[i].color,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: i == state.selectedColor
                          ? GameColors.ink
                          : GameColors.white,
                      width: i == state.selectedColor ? 6 : 4,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: GameColors.darken(kidPalette[i].color, 0.2),
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        if (state.tool == ColoringTool.fill && !simple) ...[
          _SpecialSwatch(
            key: const Key('swatch_rainbow'),
            selected: state.selectedColor == ColoringController.rainbowIndex,
            gradient: const LinearGradient(colors: rainbowColors),
            onTap: () =>
                controller.selectColor(ColoringController.rainbowIndex),
          ),
          _SpecialSwatch(
            key: const Key('swatch_glitter'),
            selected: state.selectedColor == ColoringController.glitterIndex,
            color: ColoringController.glitterColor,
            icon: Icons.auto_awesome_rounded,
            onTap: () =>
                controller.selectColor(ColoringController.glitterIndex),
          ),
          _PatternSwatch(
            key: const Key('swatch_pattern'),
            kind: state.pattern,
            color: controller.patternColor,
            selected: state.selectedColor == ColoringController.patternIndex,
            onTap: () =>
                controller.selectColor(ColoringController.patternIndex),
          ),
        ],
        if (!potInColumn && showPot) pot,
      ],
    );

    return Scaffold(
      body: GameScene(
        animated: false,
        scaleForAge: false,
        child: SafeArea(
          child: Stack(
            children: [
              Column(
                children: [
                  const SizedBox(height: 96),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                      child: Center(
                        child: AspectRatio(
                          aspectRatio: 1,
                          child: GameBoard(
                            rim: GameColors.pink,
                            child: LayoutBuilder(
                              builder: (context, box) {
                                controller.layout(box.biggest);
                                return Listener(
                                  key: coloringCanvasKey,
                                  behavior: HitTestBehavior.opaque,
                                  onPointerDown: (e) => controller.pointerDown(
                                    e.pointer,
                                    e.localPosition,
                                  ),
                                  onPointerMove: (e) => controller.pointerMove(
                                    e.pointer,
                                    e.localPosition,
                                  ),
                                  onPointerUp: (e) =>
                                      controller.pointerUp(e.pointer),
                                  onPointerCancel: (e) =>
                                      controller.pointerUp(e.pointer),
                                  child: SizedBox.expand(
                                    child: geometry == null || session == null
                                        ? null
                                        : RepaintBoundary(
                                            child: CustomPaint(
                                              painter: ColoringPainter(
                                                geometry: geometry,
                                                session: session,
                                                liveStroke: () =>
                                                    controller.liveStroke,
                                                liveStickers: () =>
                                                    controller.liveStickers,
                                                numbers: () =>
                                                    _numbers(controller),
                                                wiggleRegion: () => ref
                                                    .read(provider)
                                                    .wrongRegion,
                                                wiggle: _wiggle,
                                                ripple: () => controller.ripple,
                                                rippleProgress: _ripple,
                                                revealPicture:
                                                    controller.revealPicture,
                                                reveal: () => controller.reveal,
                                                revealed: () =>
                                                    controller.revealed,
                                                revealFade: _revealFade,
                                                repaint: controller.repaint,
                                              ),
                                            ),
                                          ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  // The palette sits on a light tray so the colours read
                  // against the hills.
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: const Color(0xD9FFFFFF),
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(color: Colors.white, width: 3),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: SizedBox(
                          height: paletteHeight,
                          child: Align(
                            alignment: Alignment.topCenter,
                            child: palette,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const Positioned(top: 16, left: 16, child: HomeButton()),
              if (sideTools)
                // Left-handed children get the tool rail on the right
                // (ADR-053).
                Positioned(
                  left: leftHanded ? null : 16,
                  right: leftHanded ? 16 : null,
                  top: 96,
                  bottom: paletteHeight + 40,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    spacing: 8,
                    children: [...tools, if (potInColumn && showPot) pot],
                  ),
                ),
              Positioned(
                top: 16,
                right: 16,
                child: Row(
                  children: [
                    GameButton(
                      key: const Key('undo_button'),
                      color: GameColors.blue,
                      icon: Icons.undo_rounded,
                      onPressed: state.canUndo && !revealing
                          ? controller.undo
                          : null,
                    ),
                    const SizedBox(width: 12),
                    GameButton(
                      key: const Key('clear_button'),
                      color: GameColors.red,
                      icon: Icons.delete_outline_rounded,
                      onPressed: state.canUndo && !revealing
                          ? () async {
                              final ok = await confirmWithPicture(
                                context,
                                Icons.delete_outline_rounded,
                              );
                              if (ok) controller.clear();
                            }
                          : null,
                    ),
                  ],
                ),
              ),
              // The done tick stands alone at the top centre, away from the
              // red clear button (UX audit minor 15), and breathes so the
              // child sees the page can be finished.
              if (state.canFinish && !revealing)
                Positioned(
                  top: 16,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Bobbing(
                      amplitude: 0,
                      scale: 0.08,
                      period: const Duration(milliseconds: 1400),
                      child: GameButton(
                        key: const Key('done_button'),
                        color: GameColors.green,
                        icon: Icons.check_rounded,
                        onPressed: controller.finish,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Picks fill or brush; the chosen one is ringed like a chosen colour.
class _ToolButton extends StatelessWidget {
  const _ToolButton({
    required this.icon,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GameButton(
    width: 64,
    height: 64,
    color: selected ? GameColors.orange : GameColors.white,
    onPressed: onTap,
    child: Icon(
      icon,
      size: 36,
      color: selected ? GameColors.white : const Color(0xFF5D4037),
    ),
  );
}

/// A numbered colour of the page palette (colour by number). The right one
/// glows amber after a wrong tap.
class _NumberSwatch extends StatelessWidget {
  const _NumberSwatch({
    required this.number,
    required this.color,
    required this.selected,
    required this.hinted,
    required this.onTap,
    super.key,
  });

  final int number;
  final Color color;
  final bool selected;
  final bool hinted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkResponse(
    onTap: onTap,
    child: Container(
      width: 64,
      height: 64,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(
          color: hinted
              ? const Color(0xFFFFB300)
              : selected
              ? const Color(0xFF212121)
              : const Color(0xFFBDBDBD),
          width: hinted || selected ? 6 : 2,
        ),
        boxShadow: hinted
            ? const [BoxShadow(color: Color(0xAAFFB300), blurRadius: 16)]
            : null,
      ),
      child: Text(
        '$number',
        style: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w800,
          color: color.computeLuminance() > 0.5
              ? const Color(0xFF212121)
              : const Color(0xFFFFFFFF),
        ),
      ),
    ),
  );
}

/// Rainbow or glitter: a fill swatch drawn as what it paints.
class _SpecialSwatch extends StatelessWidget {
  const _SpecialSwatch({
    required this.selected,
    required this.onTap,
    this.gradient,
    this.color,
    this.icon,
    super.key,
  });

  final bool selected;
  final VoidCallback onTap;
  final Gradient? gradient;
  final Color? color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => InkResponse(
    onTap: onTap,
    child: Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        color: color,
        gradient: gradient,
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? GameColors.ink : GameColors.white,
          width: selected ? 6 : 2,
        ),
      ),
      child: icon == null
          ? null
          : Icon(icon, size: 34, color: const Color(0xFFFFFFFF)),
    ),
  );
}

/// The mixing pot. Empty: a pot. Open: ringed amber, showing the first
/// colour dropped in. Holding a mix: filled with it.
class _PotSwatch extends StatelessWidget {
  const _PotSwatch({
    required this.mixing,
    required this.drop,
    required this.mixed,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final bool mixing;
  final Color? drop;
  final Color? mixed;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fill = mixing
        ? const Color(0xFFFFFFFF)
        : mixed ?? const Color(0xFFECEFF1);
    return InkResponse(
      onTap: onTap,
      child: Container(
        width: 64,
        height: 64,
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: mixing
                ? const Color(0xFFFFB300)
                : selected
                ? const Color(0xFF212121)
                : const Color(0xFFBDBDBD),
            width: mixing || selected ? 6 : 2,
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(
              Icons.soup_kitchen_rounded,
              size: 36,
              color: fill.computeLuminance() > 0.5
                  ? const Color(0xFF5D4037)
                  : const Color(0xFFFFFFFF),
            ),
            if (mixing && drop != null)
              Positioned(
                right: 4,
                top: 4,
                child: Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    color: drop,
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFF9E9E9E)),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The pattern swatch: the chosen pattern in the colour it will paint.
/// Tapping it when chosen moves to the next pattern.
class _PatternSwatch extends StatelessWidget {
  const _PatternSwatch({
    required this.kind,
    required this.color,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final PatternKind kind;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkResponse(
    onTap: onTap,
    child: Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? GameColors.ink : GameColors.white,
          width: selected ? 6 : 2,
        ),
      ),
      child: ClipOval(
        child: CustomPaint(painter: _PatternPainter(kind, color)),
      ),
    ),
  );
}

class _PatternPainter extends CustomPainter {
  const _PatternPainter(this.kind, this.color);

  final PatternKind kind;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) =>
      paintPattern(canvas, Offset.zero & size, kind, color, cell: 18);

  @override
  bool shouldRepaint(_PatternPainter old) =>
      old.kind != kind || old.color != color;
}

/// A sticker to put down: the sticker itself, ringed when chosen.
class _StickerSwatch extends StatelessWidget {
  const _StickerSwatch({
    required this.shape,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final String shape;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkResponse(
    onTap: onTap,
    child: Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        color: const Color(0xFFFFFFFF),
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? GameColors.ink : GameColors.white,
          width: selected ? 6 : 2,
        ),
      ),
      child: CustomPaint(painter: _StickerPainter(shape)),
    ),
  );
}

class _StickerPainter extends CustomPainter {
  const _StickerPainter(this.shape);

  final String shape;

  @override
  void paint(Canvas canvas, Size size) => paintSticker(
    canvas,
    StickerPlacement(
      shape: shape,
      center: size.center(Offset.zero),
      size: size.shortestSide * 0.62,
    ),
  );

  @override
  bool shouldRepaint(_StickerPainter old) => old.shape != shape;
}
