import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/coloring/page_painter.dart';
import 'package:smart_kids_doodle/core/content/content_providers.dart';
import 'package:smart_kids_doodle/core/widgets/card_face.dart';

/// A coloring page drawn fully coloured, [size] square: a picture card's
/// face, or a picture word's picture in Meet (ADR-056). When the page is
/// missing or broken it shows [fallback] (or nothing), never an error.
class PagePicture extends ConsumerWidget {
  const PagePicture(
    this.pageId, {
    required this.size,
    this.fallback,
    super.key,
  });

  final String? pageId;
  final double size;
  final Widget? fallback;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final page = switch (pageId) {
      final id? => ref.watch(contentRepositoryProvider).value?.page(id),
      null => null,
    };
    final picture = page == null ? null : CardPicture.of(page);
    return SizedBox(
      width: size,
      height: size,
      child: picture == null
          ? fallback
          : CustomPaint(painter: _PicturePainter(picture)),
    );
  }
}

class _PicturePainter extends CustomPainter {
  const _PicturePainter(this.picture);

  final CardPicture picture;

  @override
  void paint(Canvas canvas, Size size) =>
      paintColoringPage(canvas, size, picture.geometry, picture.document);

  @override
  bool shouldRepaint(_PicturePainter old) => old.picture != picture;
}
