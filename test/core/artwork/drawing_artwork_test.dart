import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_kids_doodle/core/artwork/artwork_export.dart';
import 'package:smart_kids_doodle/core/artwork/artwork_repository.dart';
import 'package:smart_kids_doodle/core/content/content_repository.dart';
import 'package:smart_kids_doodle/core/db/app_database.dart';
import 'package:smart_kids_doodle/core/db/artwork_dao.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/drawing/draw_stroke.dart';

import '../content/content_repository_test.dart' show DiskPackAssets;

final _png = Uint8List.fromList([137, 80, 78, 71, 13, 10, 26, 10]);

final _doc = DrawingDocument(
  aspect: 0.75,
  background: 'sky',
  strokes: [
    DrawStroke(
      brush: BrushType.neon,
      color: 0xFF1E88E5,
      width: 0.03,
      points: [const Offset(0.2, 0.2), const Offset(0.7, 0.6)],
      times: [0, 40],
      seed: 3,
      mirror: true,
    ),
  ],
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'a drawing saves, lists as a picture without a page, and reloads',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      await db
          .into(db.profiles)
          .insert(
            ProfilesCompanion.insert(
              id: 'p1',
              nickname: 'Mia',
              avatar: 'fox',
              ageBand: 'preK',
              createdAt: 1,
            ),
          );
      final repo = ArtworkRepository(ArtworkDao(db));
      final id = ArtworkRepository.newDrawingId('p1');
      await repo.saveDrawing(
        profileId: 'p1',
        id: id,
        document: _doc,
        thumbPng: _png,
      );
      // Saving again updates the same drawing.
      await repo.saveDrawing(
        profileId: 'p1',
        id: id,
        document: _doc,
        thumbPng: _png,
      );

      final list = await repo.list('p1');
      expect(list, hasLength(1));
      expect(list.single.kind, ArtworkRepository.drawingKind);
      expect(list.single.pageId, isNull);

      final back = await repo.loadDrawing(id);
      expect(back!.background, 'sky');
      expect(back.aspect, 0.75); // ADR-066
      expect(back.strokes.single.brush, BrushType.neon);
      expect(back.strokes.single.mirror, isTrue);
      // A coloring-only lookup does not see a drawing, and vice versa.
      expect(await repo.loadColoringById(id), isNull);
      expect(await repo.loadDrawing('missing'), isNull);

      // The parent export renders it large, in its own shape: 128 px on
      // the long (vertical) side.
      final content = await ContentRepository.load(DiskPackAssets());
      final png = await renderArtworkPng(repo, content, id, size: 128);
      expect(png, isNotNull);
      expect(ByteData.sublistView(png!).getUint32(16), 96);
      expect(ByteData.sublistView(png).getUint32(20), 128);
    },
  );
}
