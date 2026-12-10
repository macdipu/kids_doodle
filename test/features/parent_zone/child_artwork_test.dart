import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/artwork/artwork_export.dart';
import 'package:smart_kids_doodle/core/artwork/artwork_repository.dart';
import 'package:smart_kids_doodle/core/backup/backup_providers.dart';
import 'package:smart_kids_doodle/core/coloring/coloring_document.dart';
import 'package:smart_kids_doodle/core/content/content_providers.dart';
import 'package:smart_kids_doodle/core/content/content_repository.dart';
import 'package:smart_kids_doodle/core/db/app_database.dart';
import 'package:smart_kids_doodle/core/db/artwork_dao.dart';
import 'package:smart_kids_doodle/core/db/db_providers.dart';
import 'package:smart_kids_doodle/core/progress/progress_providers.dart';
import 'package:smart_kids_doodle/features/parent_zone/child_artwork_screen.dart';

import '../../core/content/content_repository_test.dart' show DiskPackAssets;
import 'backup_screen_test.dart' show FakeFiles, settle;

final _thumb = Uint8List.fromList([137, 80, 78, 71, 13, 10, 26, 10]);

/// A real 1x1 PNG, so the screen's Image.memory can decode it.
final Uint8List _pixel = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
);

Future<AppDatabase> dbWithArt({Uint8List? thumb}) async {
  final db = AppDatabase(NativeDatabase.memory());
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
  await ArtworkRepository(ArtworkDao(db)).saveColoring(
    profileId: 'p1',
    pageId: 'page_latin_A',
    document: const ColoringDocument({'r1': SolidFill(Color(0xFF43A047))}),
    thumbPng: thumb ?? _thumb,
  );
  return db;
}

void main() {
  test('renderArtworkPng draws a large PNG; missing art gives null', () async {
    final content = await ContentRepository.load(DiskPackAssets());
    final db = await dbWithArt();
    addTearDown(db.close);
    final repo = ArtworkRepository(ArtworkDao(db));
    final id = ArtworkRepository.coloringId('p1', 'page_latin_A');

    final png = await renderArtworkPng(repo, content, id, size: 512);
    expect(png, isNotNull);
    expect(png!.sublist(0, 8), _thumb); // PNG signature
    // IHDR width/height are big-endian at bytes 16..23.
    final bd = ByteData.sublistView(png);
    expect(bd.getUint32(16), 512);
    expect(bd.getUint32(20), 512);

    expect(await renderArtworkPng(repo, content, 'nope', size: 64), isNull);
  });

  testWidgets('parent sees the pictures and can delete one', (tester) async {
    late ContentRepository content;
    await tester.runAsync(() async {
      content = await ContentRepository.load(DiskPackAssets());
    });
    final db = (await tester.runAsync(() => dbWithArt(thumb: _pixel)))!;
    addTearDown(db.close);
    final files = FakeFiles(); // export is covered by the render test above
    final id = ArtworkRepository.coloringId('p1', 'page_latin_A');

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          // A live drift stream would block the delete under the fake clock.
          profilesProvider.overrideWith((ref) => const Stream.empty()),
          contentRepositoryProvider.overrideWith((ref) => content),
          backupFilesProvider.overrideWithValue(files),
        ],
        child: const MaterialApp(home: ChildArtworkScreen(profileId: 'p1')),
      ),
    );
    await settle(tester);
    expect(find.byKey(Key('export_$id')), findsOneWidget);

    await tester.tap(find.byKey(Key('delete_$id')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('confirm_delete_art')));
    await settle(tester);
    expect(find.text('No saved pictures yet.'), findsOneWidget);
    expect(await tester.runAsync(() => db.select(db.artworks).get()), isEmpty);
  });
}
