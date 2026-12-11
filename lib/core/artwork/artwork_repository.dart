import 'dart:convert';
import 'dart:typed_data';

import 'package:smart_kids_doodle/core/coloring/coloring_document.dart';
import 'package:smart_kids_doodle/core/db/artwork_dao.dart';
import 'package:smart_kids_doodle/core/db/unique_id.dart';
import 'package:smart_kids_doodle/core/drawing/draw_stroke.dart';

/// What the gallery needs to show one piece of art.
class ArtworkSummary {
  const ArtworkSummary({
    required this.id,
    required this.kind,
    required this.thumbPng,
    required this.updatedAt,
    this.pageId,
  });

  final String id;
  final String kind;
  final String? pageId;
  final Uint8List thumbPng;
  final DateTime updatedAt;
}

/// Saves and loads artwork (docs/COLORING_DRAWING.md → Saving artwork). Wraps
/// the DAO so UI code never touches the database directly.
class ArtworkRepository {
  ArtworkRepository(this._dao);

  static const coloringKind = 'coloring';
  static const drawingKind = 'drawing';

  final ArtworkDao _dao;

  /// One coloring artwork per child per page, so reopening a page resumes it.
  static String coloringId(String profileId, String pageId) =>
      'a_${profileId}_$pageId';

  Future<void> saveColoring({
    required String profileId,
    required String pageId,
    required ColoringDocument document,
    required Uint8List thumbPng,
    DateTime? now,
  }) => _dao.upsert(
    id: coloringId(profileId, pageId),
    profileId: profileId,
    pageId: pageId,
    kind: coloringKind,
    dataJson: jsonEncode(document.toJson()),
    thumbPng: thumbPng,
    at: (now ?? DateTime.now()).toUtc().millisecondsSinceEpoch,
  );

  /// The saved document for a page, or null if none (or it is unreadable; a
  /// child never sees a load error, they just start a fresh page).
  Future<ColoringDocument?> loadColoring(
    String profileId,
    String pageId,
  ) async {
    final row = await _dao.byId(coloringId(profileId, pageId));
    if (row == null) return null;
    try {
      return ColoringDocument.fromJson(
        jsonDecode(row.dataJson) as Map<String, dynamic>,
      );
    } on Object {
      return null;
    }
  }

  /// Saves a free drawing. Ids are made by [newDrawingId]; saving again
  /// with the same id updates the drawing.
  Future<void> saveDrawing({
    required String profileId,
    required String id,
    required DrawingDocument document,
    required Uint8List thumbPng,
    DateTime? now,
  }) => _dao.upsert(
    id: id,
    profileId: profileId,
    kind: drawingKind,
    dataJson: jsonEncode(document.toJson()),
    thumbPng: thumbPng,
    at: (now ?? DateTime.now()).toUtc().millisecondsSinceEpoch,
  );

  static String newDrawingId(String profileId, {DateTime? now}) =>
      uniqueId('d_${profileId}_', now ?? DateTime.now());

  /// A saved drawing by id, or null if missing or unreadable.
  Future<DrawingDocument?> loadDrawing(String id) async {
    final row = await _dao.byId(id);
    if (row == null || row.kind != drawingKind) return null;
    try {
      return DrawingDocument.fromJson(
        jsonDecode(row.dataJson) as Map<String, dynamic>,
      );
    } on Object {
      return null;
    }
  }

  /// A saved coloring document and the page it belongs to, by artwork id.
  Future<({String pageId, ColoringDocument document})?> loadColoringById(
    String id,
  ) async {
    final row = await _dao.byId(id);
    final pageId = row?.pageId;
    if (row == null || pageId == null || row.kind != coloringKind) return null;
    try {
      return (
        pageId: pageId,
        document: ColoringDocument.fromJson(
          jsonDecode(row.dataJson) as Map<String, dynamic>,
        ),
      );
    } on Object {
      return null;
    }
  }

  Future<List<ArtworkSummary>> list(String profileId) async => [
    for (final r in await _dao.forProfile(profileId))
      ArtworkSummary(
        id: r.id,
        kind: r.kind,
        pageId: r.pageId,
        thumbPng: r.thumbPng,
        updatedAt: DateTime.fromMillisecondsSinceEpoch(
          r.updatedAt,
          isUtc: true,
        ),
      ),
  ];

  Future<void> delete(String id) => _dao.deleteById(id);
}
