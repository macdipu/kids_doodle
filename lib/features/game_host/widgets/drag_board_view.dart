import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/features/game_host/game_host_controller.dart';
import 'package:smart_kids_doodle/features/game_host/widgets/drag_board_painter.dart';

const dragBoardKey = Key('drag_board');

/// Feeds pointer events to the controller and runs the 300 ms
/// float-home / shake animation after a drop.
class DragBoardView extends StatefulWidget {
  const DragBoardView({required this.controller, super.key});

  final GameHostController controller;

  @override
  State<DragBoardView> createState() => _DragBoardViewState();
}

class _DragBoardViewState extends State<DragBoardView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 300),
    value: 1,
  );

  @override
  void initState() {
    super.initState();
    widget.controller.lastDrop.addListener(_onDrop);
  }

  @override
  void dispose() {
    widget.controller.lastDrop.removeListener(_onDrop);
    _anim.dispose();
    super.dispose();
  }

  void _onDrop() {
    if (widget.controller.lastDrop.value != null) _anim.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    return Listener(
      key: dragBoardKey,
      behavior: HitTestBehavior.opaque,
      onPointerDown: (e) => c.pointerDown(e.pointer, e.localPosition),
      onPointerMove: (e) => c.pointerMove(e.pointer, e.localPosition),
      onPointerUp: (e) => c.pointerUp(e.pointer),
      onPointerCancel: (e) => c.pointerCancel(e.pointer),
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.infinite,
          painter: DragBoardPainter(
            board: () => c.board,
            round: () => c.round,
            hintPieceId: () => c.session?.hintPieceId,
            lastDrop: () => c.lastDrop.value,
            anim: _anim,
            repaint: Listenable.merge([c.repaint, c.demoFrame]),
            pictureOf: c.pictureOf,
            demoCarry: () => c.demoCarry,
          ),
        ),
      ),
    );
  }
}
