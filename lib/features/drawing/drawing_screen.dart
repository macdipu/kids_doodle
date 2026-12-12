import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/coloring/palette.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/drawing/draw_stroke.dart';
import 'package:smart_kids_doodle/core/progress/age_providers.dart';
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
import 'package:smart_kids_doodle/features/drawing/drawing_tool_set.dart';
import 'package:smart_kids_doodle/features/drawing/widgets/drawing_painter.dart';

const drawingCanvasKey = Key('draw_canvas');

/// The tool dock: the colour, brush, size and "more" buttons (ADR-071).
const drawingToolPanelKey = Key('draw_tool_panel');

/// The open tray of choices (ADR-071).
const drawingTrayKey = Key('draw_tray');

/// The shade over the canvas while a tray is open; a tap closes the tray.
const drawingTrayScrimKey = Key('draw_tray_scrim');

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

const _brown = Color(0xFF5D4037);

/// A dock button and a tray choice: a primary target (72 dp).
const _big = 72.0;

/// An action button (undo, redo, replay, clear): 64 dp.
const _small = 64.0;

/// One cell of a tray: a 72 dp choice and a little air around it.
const _trayCell = 80.0;

/// The tray's padding and border on each side.
const _trayInset = 9.0; // padding 6 + border 3

/// Gap kept around the canvas board.
const _boardGap = 6.0;

/// The trays the dock opens (ADR-071).
enum _Tray { none, colour, brush, shape, size, more }

/// The drawing pad: a canvas filling the space the tools leave, with
/// brushes, colours, sizes, shape stamps, backgrounds, mirror mode,
/// undo/redo, replay and autosave. Icons only (no text for children); the
/// name of every choice is spoken as it is picked.
///
/// The tools are on two levels (ADR-071): a dock of four big buttons that
/// show the current colour (a big blob), brush, size and paper, each
/// opening a tray of choices over the canvas that closes on a pick. Every
/// choice is visible without scrolling on a 360×640 phone and up, and the
/// canvas never changes size when a tray opens.
///
/// Portrait: Home and the actions on top, the canvas, the dock below.
/// Landscape (wider than tall): the dock stands in a side column under
/// Home and the actions on the other side, so the canvas gets the full
/// height. Left-handed children get the dock on the right in landscape and
/// in reverse order in portrait (ADR-053). A drawing keeps the shape it was
/// started in and is fitted, never stretched or cropped (ADR-066).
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
  _Tray _tray = _Tray.none;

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

  void _show(_Tray tray) => setState(() => _tray = tray);

  /// A dock button opens its tray, or closes it if it is open. The brush
  /// button also closes the stamp shapes it led to.
  void _toggle(_Tray tray) {
    final open = _tray == tray || (tray == _Tray.brush && _tray == _Tray.shape);
    _show(open ? _Tray.none : tray);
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
    final toolSet = DrawingToolSet.forBand(ref.watch(ageRulesProvider).band);
    // Replay locks the tools, so no tray stays open over it.
    final tray = state.replaying ? _Tray.none : _tray;
    final choices = _Choices(
      state: state,
      controller: controller,
      toolSet: toolSet,
      show: _show,
    );
    final dock = [
      for (final b in _dockButtons(state, tray))
        _Lock(locked: state.replaying, child: b),
    ];

    return Scaffold(
      body: GameScene(
        animated: false,
        scaleForAge: false,
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, box) {
              final portrait = box.maxWidth <= box.maxHeight;
              final area = _canvasArea(
                controller,
                dpr,
                tray == _Tray.none ? null : choices.of(tray),
                portrait: portrait,
                // In landscape "more" stands with the actions, on the right
                // for a right-handed child.
                trayRight: leftHanded || (!portrait && tray == _Tray.more),
                bottomGap: portrait ? _boardGap + 4 : _boardGap,
              );
              if (portrait) {
                return Column(
                  children: [
                    _TopBar(state: state, controller: controller),
                    Expanded(child: area),
                    _DockRow(
                      buttons: leftHanded ? dock.reversed.toList() : dock,
                    ),
                  ],
                );
              }
              return _landscape(
                state,
                controller,
                dock,
                area,
                leftHanded: leftHanded,
              );
            },
          ),
        ),
      ),
    );
  }

  /// The dock: colour (a big blob of it), brush (the stamp's shape while
  /// stamping), size (a dot that big) and more (the paper colour, with the
  /// mirror sign while mirror is on). The button of the open tray is
  /// orange.
  List<Widget> _dockButtons(DrawingViewState state, _Tray tray) {
    final brushOpen = tray == _Tray.brush || tray == _Tray.shape;
    Widget button(String key, _Tray t, bool open, Widget child) => GameButton(
      key: Key(key),
      color: open ? GameColors.orange : GameColors.white,
      onPressed: () => _toggle(t),
      child: child,
    );
    final stamping = state.brush == BrushType.stamp;
    return [
      button(
        'dock_color',
        _Tray.colour,
        tray == _Tray.colour,
        _Blob(color: Color(state.color), diameter: 46),
      ),
      button(
        'dock_brush',
        _Tray.brush,
        brushOpen,
        Icon(
          stamping
              ? _shapeIcons[state.shape] ?? _brushIcons[BrushType.stamp]
              : _brushIcons[state.brush] ?? Icons.edit_rounded,
          size: 40,
          color: brushOpen ? GameColors.white : _brown,
        ),
      ),
      button(
        'dock_size',
        _Tray.size,
        tray == _Tray.size,
        _Dot(diameter: _dotDiameter(state.sizeIndex)),
      ),
      button(
        'dock_more',
        _Tray.more,
        tray == _Tray.more,
        _Paper(
          color: _backgroundColors[state.background] ?? GameColors.white,
          mirror: state.mirror,
        ),
      ),
    ];
  }

  /// The canvas board, and over it the open tray (if any) with a shade
  /// that closes it on a tap. The tray sits by its dock button: above the
  /// dock in portrait, beside it in landscape (on the right if
  /// [trayRight]).
  Widget _canvasArea(
    DrawingController controller,
    double dpr,
    List<Widget>? tray, {
    required bool portrait,
    required bool trayRight,
    required double bottomGap,
  }) => Stack(
    fit: StackFit.expand,
    children: [
      Padding(
        padding: EdgeInsets.fromLTRB(_boardGap, 0, _boardGap, bottomGap),
        child: _canvas(controller, dpr),
      ),
      if (tray != null) ...[
        GestureDetector(
          key: drawingTrayScrimKey,
          behavior: HitTestBehavior.opaque,
          onTap: () => _show(_Tray.none),
          child: const ColoredBox(color: Color(0x33000000)),
        ),
        Padding(
          padding: const EdgeInsets.all(_boardGap),
          child: Align(
            alignment: portrait
                ? Alignment.bottomCenter
                : trayRight
                ? Alignment.centerRight
                : Alignment.centerLeft,
            child: _TrayPanel(items: tray, tall: !portrait),
          ),
        ),
      ],
    ],
  );

  /// The dock in a side column, the actions in the other, the canvas
  /// between them at full height. Home is always top-left: above the dock
  /// for right-handed children, above the actions for left-handed ones.
  /// For right-handed children "more" (paper and mirror, the least used)
  /// joins the actions, so neither column needs more than four 72 dp
  /// buttons and Home and both fit a phone's landscape height less its
  /// status bars. The gaps in a column shrink (to none) before it wraps; a
  /// column still too short for its buttons wraps into a second one.
  Widget _landscape(
    DrawingViewState state,
    DrawingController controller,
    List<Widget> dock,
    Widget area, {
    required bool leftHanded,
  }) {
    const gap = 8.0;
    final actions = _actionButtons(context, state, controller);
    // [length] is the buttons' heights added up.
    Widget rail(List<Widget> children, double length, {Key? key}) =>
        LayoutBuilder(
          builder: (context, box) {
            final spare = box.maxHeight - length;
            // Half a dp kept back, so rounding never wraps the last one.
            final fits = spare >= 0.5;
            return Wrap(
              key: key,
              direction: Axis.vertical,
              spacing: fits
                  ? ((spare - 0.5) / (children.length - 1)).clamp(0.0, gap)
                  : gap,
              runSpacing: gap,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: children,
            );
          },
        );
    const home = _big; // Home is a 72 dp button too.
    final Widget left;
    final Widget right;
    if (leftHanded) {
      left = rail([
        const HomeButton(),
        ...actions,
      ], home + actions.length * _small);
      right = rail(dock, dock.length * _big, key: drawingToolPanelKey);
    } else {
      final main = dock.take(dock.length - 1).toList();
      left = rail(
        [const HomeButton(), ...main],
        home + main.length * _big,
        key: drawingToolPanelKey,
      );
      right = rail([...actions, dock.last], actions.length * _small + _big);
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: gap, vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          left,
          Expanded(child: area),
          right,
        ],
      ),
    );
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

double _dotDiameter(int sizeIndex) => 16.0 + sizeIndex * 12;

/// Undo, redo, replay and clear.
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
      size: _small,
      onPressed: state.canUndo && !locked ? controller.undo : null,
    ),
    _Tool(
      key: const Key('redo_button'),
      icon: Icons.redo_rounded,
      size: _small,
      onPressed: state.canRedo && !locked ? controller.redo : null,
    ),
    _Tool(
      key: const Key('replay_button'),
      icon: locked ? Icons.stop_rounded : Icons.play_arrow_rounded,
      size: _small,
      onPressed: locked
          ? controller.stopReplay
          : state.isEmpty
          ? null
          : controller.startReplay,
    ),
    _Tool(
      key: const Key('clear_button'),
      icon: Icons.delete_outline_rounded,
      size: _small,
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

/// Portrait: Home and the four actions on one row, without scrolling on a
/// 360 dp phone (the gaps shrink to fit).
class _TopBar extends StatelessWidget {
  const _TopBar({required this.state, required this.controller});

  final DrawingViewState state;
  final DrawingController controller;

  @override
  Widget build(BuildContext context) {
    final actions = _actionButtons(context, state, controller);
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
      child: Row(
        children: [
          const HomeButton(),
          const SizedBox(width: 8),
          Expanded(
            child: LayoutBuilder(
              builder: (context, box) {
                final spare = box.maxWidth - actions.length * _small;
                final gap = (spare / (actions.length - 1)).clamp(0.0, 8.0);
                return Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  spacing: gap,
                  children: actions,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Portrait: the dock centred under the canvas, on a white panel.
class _DockRow extends StatelessWidget {
  const _DockRow({required this.buttons});

  final List<Widget> buttons;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: drawingToolPanelKey,
      margin: const EdgeInsets.fromLTRB(6, 0, 6, 6),
      padding: const EdgeInsets.all(6),
      decoration: _panelDecoration,
      child: LayoutBuilder(
        builder: (context, box) {
          final spare = box.maxWidth - buttons.length * _big;
          final gap = (spare / (buttons.length - 1)).clamp(0.0, 20.0);
          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: gap,
            children: buttons,
          );
        },
      ),
    );
  }
}

/// An icon button; 72 dp for a choice, 64 dp for an action.
class _Tool extends StatelessWidget {
  const _Tool({
    required this.icon,
    required this.onPressed,
    this.size = _big,
    this.selected = false,
    super.key,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final double size;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return GameButton(
      width: size,
      height: size,
      color: selected ? GameColors.orange : GameColors.white,
      onPressed: onPressed,
      child: Icon(
        icon,
        size: size * 0.53,
        color: onPressed == null || selected ? GameColors.white : _brown,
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

/// The choices of each tray. A pick sets the tool (the controller says its
/// name) and closes the tray, except the stamp brush, which turns the
/// brush tray into the stamp shapes (FR-DRW-03).
class _Choices {
  _Choices({
    required this.state,
    required this.controller,
    required this.toolSet,
    required this.show,
  });

  final DrawingViewState state;
  final DrawingController controller;
  final DrawingToolSet toolSet;
  final void Function(_Tray) show;

  VoidCallback _pick(VoidCallback set, [_Tray next = _Tray.none]) => () {
    set();
    show(next);
  };

  List<Widget> of(_Tray tray) => switch (tray) {
    _Tray.colour => colours,
    _Tray.brush => brushes,
    _Tray.shape => shapes,
    _Tray.size => sizes,
    _Tray.more => more,
    _Tray.none => const [],
  };

  List<Widget> get colours => [
    for (final i in toolSet.colors)
      _Swatch(
        key: Key('color_$i'),
        color: kidPalette[i].color,
        selected: state.color == kidPalette[i].color.toARGB32(),
        onTap: _pick(() => controller.setColor(i)),
      ),
  ];

  List<Widget> get brushes => [
    for (final b in toolSet.brushes)
      _Tool(
        key: Key('brush_${b.name}'),
        icon: _brushIcons[b]!,
        selected: state.brush == b,
        onPressed: _pick(
          () => controller.setBrush(b),
          b == BrushType.stamp ? _Tray.shape : _Tray.none,
        ),
      ),
  ];

  List<Widget> get shapes => [
    for (final name in stampShapes)
      _Tool(
        key: Key('shape_$name'),
        icon: _shapeIcons[name]!,
        selected: state.brush == BrushType.stamp && state.shape == name,
        onPressed: _pick(() => controller.setShape(name)),
      ),
  ];

  List<Widget> get sizes => [
    for (var i = 0; i < drawingSizes.length; i++)
      _SizeDot(
        key: Key('size_$i'),
        diameter: _dotDiameter(i),
        selected: state.sizeIndex == i,
        onTap: _pick(() => controller.setSize(i)),
      ),
  ];

  /// Mirror mode (FR-DRW-02), then the backgrounds (FR-DRW-04).
  List<Widget> get more => [
    _Tool(
      key: const Key('mirror_button'),
      icon: Icons.flip_rounded,
      selected: state.mirror,
      onPressed: _pick(controller.toggleMirror),
    ),
    for (final id in drawingBackgrounds)
      _Swatch(
        key: Key('bg_$id'),
        color: _backgroundColors[id]!,
        selected: state.background == id,
        onTap: _pick(() => controller.setBackground(id)),
      ),
  ];
}

/// A tray of choices in a grid of 80 dp cells. Portrait ([tall] false):
/// as many columns as the width takes, the rows balanced. Landscape: as
/// many rows as the height takes, the columns balanced. Either way it never
/// scrolls; every tray fits a 360×640 phone.
class _TrayPanel extends StatelessWidget {
  const _TrayPanel({required this.items, required this.tall});

  final List<Widget> items;
  final bool tall;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final n = items.length;
      int fit(double space) =>
          math.max(1, ((space - 2 * _trayInset) / _trayCell).floor());
      var columns = tall
          ? (n / fit(box.maxHeight)).ceil()
          : math.min(n, fit(box.maxWidth));
      columns = (n / (n / columns).ceil()).ceil();
      return Container(
        key: drawingTrayKey,
        padding: const EdgeInsets.all(6),
        decoration: _panelDecoration.copyWith(
          color: const Color(0xF2FFFFFF),
          boxShadow: const [
            BoxShadow(color: Color(0x40000000), blurRadius: 12),
          ],
        ),
        child: SizedBox(
          width: columns * _trayCell,
          child: Wrap(
            children: [
              for (final item in items)
                SizedBox.square(
                  dimension: _trayCell,
                  child: Center(child: item),
                ),
            ],
          ),
        ),
      );
    },
  );
}

final _panelDecoration = BoxDecoration(
  color: const Color(0xD9FFFFFF),
  borderRadius: BorderRadius.circular(28),
  border: Border.all(color: Colors.white, width: 3),
);

/// A colour disc with a dark rim (the dock's current colour; the rim keeps
/// white visible).
class _Blob extends StatelessWidget {
  const _Blob({required this.color, required this.diameter});

  final Color color;
  final double diameter;

  @override
  Widget build(BuildContext context) => Container(
    width: diameter,
    height: diameter,
    decoration: BoxDecoration(
      color: color,
      shape: BoxShape.circle,
      border: Border.all(color: GameColors.ink, width: 3),
    ),
  );
}

/// A black dot as big as a brush size.
class _Dot extends StatelessWidget {
  const _Dot({required this.diameter});

  final double diameter;

  @override
  Widget build(BuildContext context) => Container(
    width: diameter,
    height: diameter,
    decoration: const BoxDecoration(
      color: Color(0xFF212121),
      shape: BoxShape.circle,
    ),
  );
}

/// A sheet of the current paper, with the mirror sign while mirror is on.
class _Paper extends StatelessWidget {
  const _Paper({required this.color, required this.mirror});

  final Color color;
  final bool mirror;

  @override
  Widget build(BuildContext context) => Container(
    width: 40,
    height: 46,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(6),
      border: Border.all(color: GameColors.ink, width: 3),
    ),
    child: mirror
        ? const Icon(Icons.flip_rounded, size: 28, color: GameColors.orange)
        : null,
  );
}

/// A round colour choice; the touch area is the whole 72 dp cell.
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
          width: _big - 8,
          height: _big - 8,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(
              // A light colour gets a grey rim so it shows on the tray.
              color: selected
                  ? GameColors.ink
                  : color.computeLuminance() > 0.8
                  ? GameColors.grey
                  : GameColors.white,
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

/// A brush size choice; the touch area is the whole 72 dp cell.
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
          width: _big - 8,
          height: _big - 8,
          decoration: BoxDecoration(
            color: selected ? const Color(0xFFFFE0B2) : const Color(0xFFECEFF1),
            shape: BoxShape.circle,
            border: selected
                ? Border.all(color: GameColors.ink, width: 4)
                : null,
          ),
          child: Center(child: _Dot(diameter: diameter)),
        ),
      ),
    );
  }
}
