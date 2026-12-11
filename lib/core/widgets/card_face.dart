import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/coloring/coloring_document.dart';
import 'package:smart_kids_doodle/core/coloring/finished_picture.dart';
import 'package:smart_kids_doodle/core/coloring/page_geometry.dart';
import 'package:smart_kids_doodle/core/coloring/page_painter.dart';
import 'package:smart_kids_doodle/core/content/content_providers.dart';
import 'package:smart_kids_doodle/core/content/content_repository.dart';
import 'package:smart_kids_doodle/core/domain/content_models.dart';
import 'package:smart_kids_doodle/core/widgets/big_glyph.dart';

/// What a card looks like to a child: its glyph (A, 3), or for a picture,
/// shape or colour card its coloring page fully coloured, so no word is
/// ever shown
/// (hard rule 2). [size] is the height of the glyph or the side of the
/// picture.
class CardFace extends ConsumerWidget {
  const CardFace(
    this.card, {
    this.size = 168,
    this.glyphKey,
    this.plain = false,
    super.key,
  });

  final ContentCard card;
  final double size;
  final Key? glyphKey;

  /// Glyph only, in white without the outline (for small round tiles).
  final bool plain;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // A word in [plain] form is its letters (the category button, stickers);
    // otherwise its picture.
    if (card.isWord && plain) {
      return SizedBox(
        key: glyphKey,
        width: size * 1.6,
        height: size,
        child: FittedBox(
          child: Text(
            card.display,
            style: const TextStyle(
              fontWeight: FontWeight.w900,
              color: Colors.white,
              height: 1,
            ),
          ),
        ),
      );
    }
    if (card.showsPicture) {
      final page = switch (card.coloringPageId) {
        final id? => ref.watch(contentRepositoryProvider).value?.page(id),
        null => null,
      };
      final picture = page == null ? null : CardPicture.of(page);
      return SizedBox(
        key: glyphKey,
        width: size,
        height: size,
        child: picture == null
            // Missing art: a quiet placeholder, never an error.
            ? Icon(Icons.image_rounded, size: size * 0.6, color: Colors.white)
            : CustomPaint(painter: _PicturePainter(picture)),
      );
    }
    if (plain) {
      return Text(
        card.display,
        key: glyphKey,
        style: TextStyle(
          fontSize: size,
          fontWeight: FontWeight.w900,
          color: Colors.white,
          height: 1,
        ),
      );
    }
    return BigGlyph(card.display, size: size, glyphKey: glyphKey);
  }
}

/// A picture card's page parsed once and kept, since tiles rebuild
/// often. Also drawn on drag-game pieces (picture sort).
class CardPicture {
  CardPicture(this.geometry, this.document);

  static final _cache = <String, CardPicture?>{};

  static CardPicture? of(ColoringPage page) => _cache.putIfAbsent(page.id, () {
    try {
      final g = PageGeometry.fromPage(page);
      return CardPicture(g, finishedPicture(page, g));
    } on FormatException catch (e) {
      debugPrint('Picture ${page.id} is invalid (placeholder): $e');
      return null;
    }
  });

  /// The picture of the picture card [cardId], or null when there is none
  /// (not a picture card, or its art is missing or broken).
  static CardPicture? forCard(ContentRepository? repo, String cardId) {
    final pageId = repo?.card(cardId)?.coloringPageId;
    final page = pageId == null ? null : repo?.page(pageId);
    return page == null ? null : of(page);
  }

  final PageGeometry geometry;
  final ColoringDocument document;

  /// Draws the picture fitted into [rect].
  void paintIn(Canvas canvas, Rect rect) {
    canvas
      ..save()
      ..translate(rect.left, rect.top);
    paintColoringPage(canvas, rect.size, geometry, document);
    canvas.restore();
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
