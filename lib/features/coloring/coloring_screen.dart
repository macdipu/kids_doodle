import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/coloring/palette.dart';
import 'package:smart_kids_doodle/core/widgets/home_button.dart';
import 'package:smart_kids_doodle/features/coloring/coloring_controller.dart';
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
    with WidgetsBindingObserver {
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
    super.dispose();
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

    final geometry = controller.geometry;
    final session = controller.session;

    return Scaffold(
      backgroundColor: const Color(0xFFFFF8E1),
      body: SafeArea(
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 96, 16, 112),
              child: Center(
                child: AspectRatio(
                  aspectRatio: 1,
                  child: LayoutBuilder(
                    builder: (context, box) {
                      controller.layout(box.biggest);
                      return GestureDetector(
                        key: coloringCanvasKey,
                        behavior: HitTestBehavior.opaque,
                        onTapDown: (d) => controller.tap(d.localPosition),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(28),
                          ),
                          child: geometry == null || session == null
                              ? null
                              : RepaintBoundary(
                                  child: CustomPaint(
                                    painter: ColoringPainter(
                                      geometry: geometry,
                                      session: session,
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
            const Positioned(top: 16, left: 16, child: HomeButton()),
            Positioned(
              top: 16,
              right: 16,
              child: Row(
                children: [
                  SizedBox(
                    width: 72,
                    height: 72,
                    child: IconButton.filledTonal(
                      key: const Key('undo_button'),
                      iconSize: 40,
                      onPressed: state.canUndo ? controller.undo : null,
                      icon: const Icon(Icons.undo_rounded),
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 72,
                    height: 72,
                    child: IconButton.filledTonal(
                      key: const Key('clear_button'),
                      iconSize: 40,
                      onPressed: state.canUndo
                          ? () async {
                              final ok = await confirmWithPicture(
                                context,
                                Icons.delete_outline_rounded,
                              );
                              if (ok) controller.clear();
                            }
                          : null,
                      icon: const Icon(Icons.delete_outline_rounded),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 8,
              right: 8,
              bottom: 8,
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (var i = 0; i < kidPalette.length; i++)
                    InkResponse(
                      key: Key('swatch_$i'),
                      onTap: () => controller.selectColor(i),
                      child: Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: kidPalette[i].color,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: i == state.selectedColor
                                ? const Color(0xFF212121)
                                : const Color(0xFFBDBDBD),
                            width: i == state.selectedColor ? 6 : 2,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
