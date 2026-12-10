import 'dart:typed_data';

import 'package:smart_kids_doodle/core/artwork/artwork_repository.dart';
import 'package:smart_kids_doodle/core/coloring/page_geometry.dart';
import 'package:smart_kids_doodle/core/coloring/page_painter.dart';
import 'package:smart_kids_doodle/core/content/content_repository.dart';
import 'package:smart_kids_doodle/core/drawing/brush_renderer.dart';

/// Renders a saved coloring page or drawing as a large PNG for a parent to keep or
/// print (FR-PAR-05). It redraws from the vector data (ADR-016), so the
/// result is sharp at any size. Null if the art or its page is missing.
Future<Uint8List?> renderArtworkPng(
  ArtworkRepository artwork,
  ContentRepository content,
  String artworkId, {
  int size = 1536,
}) async {
  final drawing = await artwork.loadDrawing(artworkId);
  if (drawing != null) return await renderDrawingPng(drawing, size: size);
  final saved = await artwork.loadColoringById(artworkId);
  if (saved == null) return null;
  final page = content.page(saved.pageId);
  if (page == null) return null;
  return await renderPagePng(
    PageGeometry.fromPage(page),
    saved.document,
    size: size,
  );
}
