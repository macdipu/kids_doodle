import 'dart:typed_data';
import 'dart:ui' show Color;

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_kids_doodle/core/artwork/artwork_repository.dart';
import 'package:smart_kids_doodle/core/coloring/coloring_document.dart';
import 'package:smart_kids_doodle/core/coloring/page_geometry.dart';
import 'package:smart_kids_doodle/core/coloring/page_painter.dart';
import 'package:smart_kids_doodle/core/content/content_repository.dart';
import 'package:smart_kids_doodle/core/db/app_database.dart';
import 'package:smart_kids_doodle/core/db/artwork_dao.dart';
import 'package:smart_kids_doodle/core/db/profile_dao.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/progress/profile_repository.dart';

import '../content/content_repository_test.dart' show DiskPackAssets;

final _png = Uint8List.fromList([137, 80, 78, 71, 13, 10, 26, 10]);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ColoringDocument JSON', () {
    test('round-trips solid fills', () {
      const doc = ColoringDocument({
        'r1': SolidFill(Color(0xFF43A047)),
        'r2': SolidFill(Color(0xFFE53935)),
      });
      final back = ColoringDocument.fromJson(doc.toJson());
      expect(back.fills, doc.fills);
    });

    test('drops fills it does not understand instead of failing', () {
      final back = ColoringDocument.fromJson({
        'version': 2,
        'fills': {
          'r1': {'type': 'solid', 'color': 0xFF112233},
          'r2': {'type': 'sparkle-from-the-future'},
          'r3': 'garbage',
        },
      });
      expect(back.fills.keys, ['r1']);
      expect(ColoringDocument.fromJson({}).fills, isEmpty);
    });
  });

  test('renderPagePng makes a valid square PNG of a real page', () async {
    final repo = await ContentRepository.load(DiskPackAssets());
    final geo = PageGeometry.fromPage(repo.page('page_latin_A')!);
    final bytes = await renderPagePng(
      geo,
      const ColoringDocument({'r1': SolidFill(Color(0xFF43A047))}),
      size: 64,
    );
    expect(bytes.sublist(0, 8), _png); // PNG signature
    expect(bytes.length, greaterThan(100));
  });

  group('ArtworkRepository', () {
    late AppDatabase db;
    late ArtworkRepository repo;
    late String kid;

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      repo = ArtworkRepository(ArtworkDao(db));
      kid = (await ProfileRepository(
        ProfileDao(db),
      ).create(nickname: 'Kid', avatar: 'fox', ageBand: AgeBand.preK)).id;
    });
    tearDown(() => db.close());

    const green = ColoringDocument({'r1': SolidFill(Color(0xFF43A047))});
    const both = ColoringDocument({
      'r1': SolidFill(Color(0xFF43A047)),
      'r2': SolidFill(Color(0xFF1E88E5)),
    });

    test('saves and loads a page, one artwork per child and page', () async {
      expect(await repo.loadColoring(kid, 'page_latin_A'), isNull);
      await repo.saveColoring(
        profileId: kid,
        pageId: 'page_latin_A',
        document: green,
        thumbPng: _png,
        now: DateTime.utc(2026, 1, 1),
      );
      await repo.saveColoring(
        profileId: kid,
        pageId: 'page_latin_A',
        document: both,
        thumbPng: _png,
        now: DateTime.utc(2026, 1, 2),
      );
      final loaded = await repo.loadColoring(kid, 'page_latin_A');
      expect(loaded!.filledCount, 2);
      expect(await repo.list(kid), hasLength(1));
    });

    test('list is newest first and keeps the original created time', () async {
      Future<void> save(String page, DateTime at) => repo.saveColoring(
        profileId: kid,
        pageId: page,
        document: green,
        thumbPng: _png,
        now: at,
      );
      await save('page_latin_A', DateTime.utc(2026, 1, 1));
      await save('page_latin_B', DateTime.utc(2026, 1, 2));
      await save('page_latin_A', DateTime.utc(2026, 1, 3)); // touched again

      final list = await repo.list(kid);
      expect(list.map((a) => a.pageId), ['page_latin_A', 'page_latin_B']);
      final row = (await db.select(db.artworks).get()).firstWhere(
        (r) => r.pageId == 'page_latin_A',
      );
      expect(row.createdAt, DateTime.utc(2026, 1, 1).millisecondsSinceEpoch);
      expect(row.updatedAt, DateTime.utc(2026, 1, 3).millisecondsSinceEpoch);
    });

    test('unreadable saved data loads as a fresh page, not an error', () async {
      await ArtworkDao(db).upsert(
        id: ArtworkRepository.coloringId(kid, 'page_latin_A'),
        profileId: kid,
        kind: ArtworkRepository.coloringKind,
        dataJson: '{not json',
        thumbPng: _png,
        at: 1,
        pageId: 'page_latin_A',
      );
      expect(await repo.loadColoring(kid, 'page_latin_A'), isNull);
    });

    test('delete removes it; deleting the child removes their art', () async {
      await repo.saveColoring(
        profileId: kid,
        pageId: 'page_latin_A',
        document: green,
        thumbPng: _png,
      );
      await repo.delete(ArtworkRepository.coloringId(kid, 'page_latin_A'));
      expect(await repo.list(kid), isEmpty);

      await repo.saveColoring(
        profileId: kid,
        pageId: 'page_latin_B',
        document: green,
        thumbPng: _png,
      );
      await ProfileRepository(ProfileDao(db)).delete(kid);
      expect(await db.select(db.artworks).get(), isEmpty);
    });
  });
}
