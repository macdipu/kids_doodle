import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/features/trace/trace_controller.dart';
import 'package:smart_kids_doodle/features/trace/widgets/trace_painter.dart';

const traceCanvasKey = Key('trace_canvas');

/// Trace step. Icons only (no text for children): home button top-left,
/// three stars top-centre, glyph canvas in the middle.
class TraceScreen extends ConsumerWidget {
  const TraceScreen({required this.cardId, required this.mode, super.key});

  final String cardId;
  final TraceMode mode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = traceControllerProvider(cardId, mode);
    final state = ref.watch(provider);
    final controller = ref.read(provider.notifier);

    return Scaffold(
      backgroundColor: const Color(0xFFFFF8E1),
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 96, 16, 16),
                child: Center(
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: LayoutBuilder(
                      builder: (context, box) {
                        final size = box.biggest;
                        scheduleMicrotask(() => controller.layout(size));
                        return Listener(
                          key: traceCanvasKey,
                          behavior: HitTestBehavior.opaque,
                          onPointerDown: (e) => controller.pointerDown(
                            e.pointer,
                            e.localPosition,
                          ),
                          onPointerMove: (e) => controller.pointerMove(
                            e.pointer,
                            e.localPosition,
                          ),
                          onPointerUp: (e) => controller.pointerUp(e.pointer),
                          onPointerCancel: (e) =>
                              controller.pointerUp(e.pointer),
                          child: RepaintBoundary(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(28),
                              ),
                              child: CustomPaint(
                                painter: TracePainter(
                                  session: controller.session,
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
            Positioned(
              top: 16,
              left: 16,
              child: SizedBox(
                width: 72,
                height: 72,
                child: IconButton.filled(
                  key: const Key('home_button'),
                  iconSize: 40,
                  onPressed: () => context.go('/'),
                  icon: const Icon(Icons.home_rounded),
                ),
              ),
            ),
            Positioned(
              top: 24,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 1; i <= 3; i++)
                    Icon(
                      i <= state.stars
                          ? Icons.star_rounded
                          : Icons.star_border_rounded,
                      size: 56,
                      color: const Color(0xFFFFB300),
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
