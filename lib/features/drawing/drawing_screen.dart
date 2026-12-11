import 'dart:async';
import 'dart:math' as math;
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

/// The landscape tool panel (ADR-066).
const drawingToolPanelKey = Key('draw_tool_panel');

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

/// One grid cell of the landscape tool panel: every tool is at least 64 dp.
const _cell = 72.0;

/// Gap between tool groups in the landscape panel.
const _groupGap = 8.0;

/// The tool panel's padding and border on each side.
const double _panelInset = 9; // padding 6 + border 3

/// Gap kept around the canvas board (its drop edge needs a little more
/// below).
const _boardGap = 6.0;

/// The drawing pad: a canvas filling the space the tools leave, with
/// brushes, colours, sizes, shape stamps, backgrounds, mirror mode,
/// undo/redo, replay and autosave. Icons only (no text for children); colour
/// and shape names are spoken.
///
/// Portrait: actions on top, canvas, three scrolling tool rows below.
/// Landscape (wider than tall): the tools stand in side columns so the canvas
/// gets the full height; left-handed children get the tool panel on the
/// right (ADR-053, ADR-066). A drawing keeps the shape it was started in and
/// is fitted, never stretched or cropped, on any other screen.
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
    final leftHanded = watchLeftHanded(ref);
    final tools = _ToolGroups(state: state, controller: controller);
    final canvas = _canvas(controller, dpr);

    return Scaffold(
      body: GameScene(
        animated: false,
        scaleForAge: false,
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, box) {
              if (box.maxWidth <= box.maxHeight) {
                return Column(
                  children: [
                    _TopBar(state: state, controller: controller),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          _boardGap,
                          0,
                          _boardGap,
                          _boardGap + 4,
                        ),
                        child: canvas,
                      ),
                    ),
                    _Lock(
                      locked: state.replaying,
                      child: _ToolRows(tools: tools, leftHanded: leftHanded),
                    ),
                  ],
                );
              }
              return _landscape(
                box.biggest,
                state,
                controller,
                tools,
                canvas,
                leftHanded: leftHanded,
              );
            },
          ),
        ),
      ),
    );
  }

  /// Tools in side columns, the canvas between them at full height. Home is
  /// always top-left; the tool panel is on the left for right-handed
  /// children and on the right for left-handed ones, the actions opposite.
  Widget _landscape(
    Size box,
    DrawingViewState state,
    DrawingController controller,
    _ToolGroups tools,
    Widget canvas, {
    required bool leftHanded,
  }) {
    const gap = 8.0;
    final columns = _panelColumns(box);
    final panel = _Lock(
      locked: state.replaying,
      child: _ToolPanel(tools: tools, columns: columns),
    );
    final actions = _actionButtons(context, state, controller);
    Widget rail(List<Widget> children) => Wrap(
      direction: Axis.vertical,
      spacing: gap,
      runSpacing: gap,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: children,
    );
    final Widget left;
    final Widget right;
    if (leftHanded) {
      left = rail([const HomeButton(), ...actions]);
      right = panel;
    } else {
      left = Column(
        children: [
          const HomeButton(),
          const SizedBox(height: gap),
          Expanded(child: panel),
        ],
      );
      right = rail(actions);
    }
    return Padding(
      padding: const EdgeInsets.all(gap),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          left,
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                _boardGap,
                0,
                _boardGap,
                _boardGap,
              ),
              child: canvas,
            ),
          ),
          right,
        ],
      ),
    );
  }

  /// Columns of the landscape tool panel: the fewest (2 to 4) that show
  /// every tool without scrolling, stamp shapes included so the canvas never
  /// changes size with the brush. If none fits, 3 when the canvas still gets
  /// at least a square, else 2; the panel then scrolls.
  int _panelColumns(Size box) {
    final groups = [
      drawingBrushes.length,
      stampShapes.length,
      kidPalette.length,
      drawingSizes.length + 1, // with mirror
      drawingBackgrounds.length,
    ];
    final height = box.height - 16 - _cell - 8; // padding, Home, gap
    double needs(int columns) =>
        groups.fold<double>(0, (h, n) => h + (n / columns).ceil() * _cell) +
        (groups.length - 1) * _groupGap +
        2 * _panelInset;
    for (var c = 2; c <= 4; c++) {
      if (needs(c) <= height) return c;
    }
    // Outer padding, a 3-column panel, the actions rail, gaps and the rim.
    const chrome = 16 + 3 * _cell + 2 * _panelInset + _cell + 2 * 8.0 + 12;
    final canvasWidth = box.width - chrome - 2 * _boardGap;
    return canvasWidth >= box.height ? 3 : 2;
  }

  /// The canvas board: the drawing's aspect fitted into the space it is
  /// given (ADR-066); a new drawing takes that space's shape.
  Widget _canvas(DrawingController controller, double dpr) => LayoutBuilder(
    builder: (context, box) {
      const rim = GameBoard.rimWidth * 2;
      final size = controller.fitCanvas(
        Size(math.max(0, box.maxWidth - rim), math.max(0, box.maxHeight - rim)),
      );
      if (size.isEmpty) return const SizedBox();
      return Center(
        child: SizedBox(
          width: size.width + rim,
          height: size.height + rim,
          child: GameBoard(
            rim: GameColors.purple,
            child: Listener(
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
              onPointerUp: (e) => controller.pointerUp(e.pointer),
              onPointerCancel: (e) => controller.pointerCancel(e.pointer),
              child: RepaintBoundary(
                child: CustomPaint(
                  size: size,
                  painter: DrawingPainter(
                    controller: controller,
                    cache: _cache,
                    devicePixelRatio: dpr,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

/// Undo, redo, replay and clear. (Mirror is a drawing tool and sits with
/// the sizes, so the actions fit beside Home on a phone.)
List<Widget> _actionButtons(
  BuildContext context,
  DrawingViewState state,
  DrawingController controller,
) {
  final locked = state.replaying;
  return [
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
  ];
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.state, required this.controller});

  final DrawingViewState state;
  final DrawingController controller;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
      child: Row(
        children: [
          const HomeButton(),
          const SizedBox(width: 8),
          // Against the right edge; scrolls only on a screen too narrow
          // for all of them.
          Expanded(
            child: LayoutBuilder(
              builder: (context, box) => SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minWidth: box.maxWidth),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: _actionButtons(context, state, controller),
                  ),
                ),
              ),
            ),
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

/// Fades the tools and ignores touches while the drawing replays.
class _Lock extends StatelessWidget {
  const _Lock({required this.locked, required this.child});

  final bool locked;
  final Widget child;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    ignoring: locked,
    child: Opacity(opacity: locked ? 0.4 : 1, child: child),
  );
}

/// The tool buttons, by group, shared by the portrait rows and the
/// landscape panel.
class _ToolGroups {
  _ToolGroups({required this.state, required this.controller});

  final DrawingViewState state;
  final DrawingController controller;

  bool get stamp => state.brush == BrushType.stamp;

  List<Widget> get brushes => [
    for (final b in drawingBrushes)
      _Tool(
        key: Key('brush_${b.name}'),
        icon: _brushIcons[b]!,
        selected: state.brush == b,
        onPressed: () => controller.setBrush(b),
      ),
  ];

  List<Widget> get colours => [
    for (var i = 0; i < kidPalette.length; i++)
      _Swatch(
        key: Key('color_$i'),
        color: kidPalette[i].color,
        selected: state.color == kidPalette[i].color.toARGB32(),
        onTap: () => controller.setColor(i),
      ),
  ];

  /// Mirror mode (FR-DRW-02), then the brush sizes.
  List<Widget> get sizes => [
    _Tool(
      key: const Key('mirror_button'),
      icon: Icons.flip_rounded,
      selected: state.mirror,
      onPressed: controller.toggleMirror,
    ),
    for (var i = 0; i < drawingSizes.length; i++)
      _SizeDot(
        key: Key('size_$i'),
        diameter: 16.0 + i * 12,
        selected: state.sizeIndex == i,
        onTap: () => controller.setSize(i),
      ),
  ];

  List<Widget> get backgrounds => [
    for (final id in drawingBackgrounds)
      _Swatch(
        key: Key('bg_$id'),
        color: _backgroundColors[id]!,
        selected: state.background == id,
        onTap: () => controller.setBackground(id),
      ),
  ];

  /// Only while the stamp brush is chosen (FR-DRW-03).
  List<Widget> get shapes => [
    if (stamp)
      for (final name in stampShapes)
        _Tool(
          key: Key('shape_$name'),
          icon: _shapeIcons[name]!,
          selected: state.shape == name,
          onPressed: () => controller.setShape(name),
        ),
  ];
}

/// Portrait: three rows under the canvas, each scrolling sideways. The stamp
/// shapes join the third row (before the backgrounds) rather than adding a
/// fourth, so the canvas does not change size when the brush does.
class _ToolRows extends StatelessWidget {
  const _ToolRows({required this.tools, required this.leftHanded});

  final _ToolGroups tools;

  /// Left-handed children get the tool rows against the right edge
  /// (ADR-053).
  final bool leftHanded;

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(width: 12);
    final shapes = tools.shapes;
    return Container(
      margin: const EdgeInsets.fromLTRB(6, 0, 6, 6),
      padding: const EdgeInsets.all(6),
      decoration: _panelDecoration,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _Row(end: leftHanded, children: tools.brushes),
          _Row(end: leftHanded, children: tools.colours),
          _Row(
            end: leftHanded,
            children: [
              ...tools.sizes,
              gap,
              if (shapes.isNotEmpty) ...[...shapes, gap],
              ...tools.backgrounds,
            ],
          ),
        ],
      ),
    );
  }
}

/// Landscape: the tool groups in a grid [columns] cells wide, scrolling up
/// and down if the screen is too short for all of them.
class _ToolPanel extends StatelessWidget {
  const _ToolPanel({required this.tools, required this.columns});

  final _ToolGroups tools;
  final int columns;

  @override
  Widget build(BuildContext context) {
    Widget group(List<Widget> items) => SizedBox(
      width: columns * _cell,
      child: Wrap(
        children: [
          for (final item in items)
            SizedBox.square(
              dimension: _cell,
              child: Center(child: item),
            ),
        ],
      ),
    );
    final shapes = tools.shapes;
    return Container(
      key: drawingToolPanelKey,
      width: columns * _cell + 2 * _panelInset,
      padding: const EdgeInsets.all(6),
      decoration: _panelDecoration,
      child: SingleChildScrollView(
        child: Column(
          spacing: _groupGap,
          children: [
            group(tools.brushes),
            if (shapes.isNotEmpty) group(shapes),
            group(tools.colours),
            group(tools.sizes),
            group(tools.backgrounds),
          ],
        ),
      ),
    );
  }
}

final _panelDecoration = BoxDecoration(
  color: const Color(0xD9FFFFFF),
  borderRadius: BorderRadius.circular(28),
  border: Border.all(color: Colors.white, width: 3),
);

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

/// A round colour button; the touch area is the full 64 dp cell.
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
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(4),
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

/// A brush size choice; the touch area is the full 64 dp cell.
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
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(4),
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
