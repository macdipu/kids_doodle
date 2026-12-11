import 'dart:async';
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/coloring/palette.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/drawing/draw_stroke.dart';
import 'package:smart_kids_doodle/core/progress/handedness.dart';
import 'package:smart_kids_doodle/core/shapes/shape_paths.dart';
import 'package:smart_kids_doodle/core/widgets/game_board.dart';
import 'package:smart_kids_doodle/core/widgets/game_button.dart';
import 'package:smart_kids_doodle/core/widgets/game_colors.dart';
import 'package:smart_kids_doodle/core/widgets/game_scene.dart';
import 'package:smart_kids_doodle/core/widgets/home_button.dart';
import 'package:smart_kids_doodle/features/coloring/widgets/confirm_picture_dialog.dart';
import 'package:smart_kids_doodle/features/drawing/drawing_controller.dart';
import 'package:smart_kids_doodle/features/drawing/drawing_state.dart';
import 'package:smart_kids_doodle/features/drawing/widgets/drawing_painter.dart';

const drawingCanvasKey = Key('draw_canvas');

const _brushIcons = <BrushType, IconData>{
  BrushType.crayon: Icons.edit_rounded,
  BrushType.marker: Icons.border_color_rounded,
  BrushType.paint: Icons.brush_rounded,
  BrushType.chalk: Icons.gesture_rounded,
  BrushType.rainbow: Icons.looks_rounded,
  BrushType.glitter: Icons.auto_awesome_rounded,
  BrushType.neon: Icons.flare_rounded,
  BrushType.stamp: Icons.stars_rounded,
};

const _shapeIcons = <String, IconData>{
  'circle': Icons.circle,
  'square': Icons.square_rounded,
  'triangle': Icons.change_history_rounded,
  'star': Icons.star_rounded,
  'heart': Icons.favorite_rounded,
  'diamond': Icons.diamond_rounded,
};

const _backgroundColors = <String, Color>{
  'white': Color(0xFFFFFFFF),
  'cream': Color(0xFFFFF8E1),
  'sky': Color(0xFF4FC3F7),
  'grass': Color(0xFF81C784),
  'night': Color(0xFF283593),
  'sand': Color(0xFFFFE0B2),
};

/// The drawing pad: a square canvas with brushes, colours, sizes, shape
/// stamps, backgrounds, mirror mode, undo/redo, replay and autosave. Icons
/// only (no text for children); colour and shape names are spoken.
class DrawingScreen extends ConsumerStatefulWidget {
  const DrawingScreen({this.artworkId = newDrawing, super.key});

  final String artworkId;

  @override
  ConsumerState<DrawingScreen> createState() => _DrawingScreenState();
}

class _DrawingScreenState extends ConsumerState<DrawingScreen>
    with WidgetsBindingObserver {
  final _cache = StrokeCache();
  DrawingController? _controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    // Save while the baked image still exists, so the thumbnail is scaled
    // from it (ADR-064); the save takes its own handle synchronously.
    final controller = _controller;
    if (controller != null) {
      unawaited(controller.saveNow());
      controller.bakedImage = null;
    }
    _cache.dispose();
    super.dispose();
  }

  /// Save when the app goes to the background (NFR-14).
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden) {
      unawaited(
        ref
            .read(drawingControllerProvider(widget.artworkId).notifier)
            .saveNow(),
      );
    }
  }

  /// A stylus reports pressure; fingers and mice do not (FR-DRW-06).
  double? _pressure(PointerEvent e) {
    final isStylus =
        e.kind == PointerDeviceKind.stylus ||
        e.kind == PointerDeviceKind.invertedStylus;
    if (!isStylus || e.pressureMax <= e.pressureMin) return null;
    return (e.pressure - e.pressureMin) / (e.pressureMax - e.pressureMin);
  }

  @override
  Widget build(BuildContext context) {
    final provider = drawingControllerProvider(widget.artworkId);
    final state = ref.watch(provider);
    final controller = ref.read(provider.notifier)
      ..bakedImage = (doc) => _cache.snapshot(doc.background, doc.strokes);
    _controller = controller;
    final dpr = MediaQuery.devicePixelRatioOf(context);

    return Scaffold(
      body: GameScene(
        animated: false,
        scaleForAge: false,
        child: SafeArea(
          child: Column(
            children: [
              _TopBar(state: state, controller: controller),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Center(
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: GameBoard(
                        rim: GameColors.purple,
                        child: LayoutBuilder(
                          builder: (context, box) {
                            controller.layout(box.maxWidth);
                            return Listener(
                              key: drawingCanvasKey,
                              behavior: HitTestBehavior.opaque,
                              onPointerDown: (e) => controller.pointerDown(
                                e.pointer,
                                e.localPosition,
                                pressure: _pressure(e),
                              ),
                              onPointerMove: (e) => controller.pointerMove(
                                e.pointer,
                                e.localPosition,
                                pressure: _pressure(e),
                              ),
                              onPointerUp: (e) =>
                                  controller.pointerUp(e.pointer),
                              onPointerCancel: (e) =>
                                  controller.pointerCancel(e.pointer),
                              child: RepaintBoundary(
                                child: CustomPaint(
                                  size: Size.infinite,
                                  painter: DrawingPainter(
                                    controller: controller,
                                    cache: _cache,
                                    devicePixelRatio: dpr,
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
              _ToolPanel(
                state: state,
                controller: controller,
                leftHanded: watchLeftHanded(ref),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.state, required this.controller});

  final DrawingViewState state;
  final DrawingController controller;

  @override
  Widget build(BuildContext context) {
    final locked = state.replaying;
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Row(
        children: [
          const HomeButton(),
          const Spacer(),
          _Tool(
            key: const Key('undo_button'),
            icon: Icons.undo_rounded,
            onPressed: state.canUndo && !locked ? controller.undo : null,
          ),
          _Tool(
            key: const Key('redo_button'),
            icon: Icons.redo_rounded,
            onPressed: state.canRedo && !locked ? controller.redo : null,
          ),
          _Tool(
            key: const Key('mirror_button'),
            icon: Icons.flip_rounded,
            selected: state.mirror,
            onPressed: locked ? null : controller.toggleMirror,
          ),
          _Tool(
            key: const Key('replay_button'),
            icon: locked ? Icons.stop_rounded : Icons.play_arrow_rounded,
            onPressed: locked
                ? controller.stopReplay
                : state.isEmpty
                ? null
                : controller.startReplay,
          ),
          _Tool(
            key: const Key('clear_button'),
            icon: Icons.delete_outline_rounded,
            onPressed: state.isEmpty || locked
                ? null
                : () async {
                    final ok = await confirmWithPicture(
                      context,
                      Icons.delete_outline_rounded,
                    );
                    if (ok) controller.clear();
                  },
          ),
        ],
      ),
    );
  }
}

/// A 64 dp touch target with an icon (the minimum for child screens).
class _Tool extends StatelessWidget {
  const _Tool({
    required this.icon,
    required this.onPressed,
    this.selected = false,
    super.key,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: GameButton(
        width: 64,
        height: 64,
        color: selected ? GameColors.orange : GameColors.white,
        onPressed: onPressed,
        child: Icon(
          icon,
          size: 34,
          color: onPressed == null
              ? GameColors.white
              : selected
              ? GameColors.white
              : const Color(0xFF5D4037),
        ),
      ),
    );
  }
}

class _ToolPanel extends StatelessWidget {
  const _ToolPanel({
    required this.state,
    required this.controller,
    required this.leftHanded,
  });

  final DrawingViewState state;
  final DrawingController controller;

  /// Left-handed children get the tool rows against the right edge
  /// (ADR-053).
  final bool leftHanded;

  @override
  Widget build(BuildContext context) {
    final locked = state.replaying;
    return IgnorePointer(
      ignoring: locked,
      child: Opacity(
        opacity: locked ? 0.4 : 1,
        child: Container(
          margin: const EdgeInsets.fromLTRB(8, 8, 8, 8),
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: const Color(0xD9FFFFFF),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: Colors.white, width: 3),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _Row(
                end: leftHanded,
                children: [
                  for (final b in drawingBrushes)
                    _Tool(
                      key: Key('brush_${b.name}'),
                      icon: _brushIcons[b]!,
                      selected: state.brush == b,
                      onPressed: () => controller.setBrush(b),
                    ),
                ],
              ),
              _Row(
                end: leftHanded,
                children: [
                  for (var i = 0; i < kidPalette.length; i++)
                    _Swatch(
                      key: Key('color_$i'),
                      color: kidPalette[i].color,
                      selected: state.color == kidPalette[i].color.toARGB32(),
                      onTap: () => controller.setColor(i),
                    ),
                ],
              ),
              _Row(
                end: leftHanded,
                children: [
                  for (var i = 0; i < drawingSizes.length; i++)
                    _SizeDot(
                      key: Key('size_$i'),
                      diameter: 16.0 + i * 12,
                      selected: state.sizeIndex == i,
                      onTap: () => controller.setSize(i),
                    ),
                  const SizedBox(width: 12),
                  for (final id in drawingBackgrounds)
                    _Swatch(
                      key: Key('bg_$id'),
                      color: _backgroundColors[id]!,
                      selected: state.background == id,
                      onTap: () => controller.setBackground(id),
                    ),
                ],
              ),
              // The stamp brush shows its shapes on a row of their own.
              if (state.brush == BrushType.stamp)
                _Row(
                  end: leftHanded,
                  children: [
                    for (final name in stampShapes)
                      _Tool(
                        key: Key('shape_$name'),
                        icon: _shapeIcons[name]!,
                        selected: state.shape == name,
                        onPressed: () => controller.setShape(name),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A row of tools that scrolls sideways when it is wider than the screen.
/// With [end] it starts from the right edge; the tools keep their order.
class _Row extends StatelessWidget {
  const _Row({required this.children, this.end = false});

  final List<Widget> children;
  final bool end;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 68,
      child: ListView(
        scrollDirection: Axis.horizontal,
        reverse: end,
        children: [Row(children: children)],
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.color,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(4),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(
              color: selected ? GameColors.ink : GameColors.white,
              width: selected ? 5 : 3,
            ),
            boxShadow: [
              BoxShadow(
                color: GameColors.darken(color, 0.2),
                offset: const Offset(0, 3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SizeDot extends StatelessWidget {
  const _SizeDot({
    required this.diameter,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final double diameter;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(4),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: selected ? const Color(0xFFFFE0B2) : const Color(0xFFECEFF1),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Container(
              width: diameter,
              height: diameter,
              decoration: const BoxDecoration(
                color: Color(0xFF212121),
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
