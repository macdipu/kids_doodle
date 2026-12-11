import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_kids_doodle/core/artwork/artwork_repository.dart';
import 'package:smart_kids_doodle/core/backup/backup_service.dart';
import 'package:smart_kids_doodle/core/db/app_database.dart';
import 'package:smart_kids_doodle/core/db/artwork_dao.dart';
import 'package:smart_kids_doodle/core/db/progress_dao.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/domain/profile_models.dart';
import 'package:smart_kids_doodle/core/drawing/draw_stroke.dart';
import 'package:smart_kids_doodle/core/progress/progress_service.dart';

AppDatabase memoryDb() => AppDatabase(NativeDatabase.memory());

Future<void> seed(AppDatabase db) async {
  await db
      .into(db.profiles)
      .insert(
        ProfilesCompanion.insert(
          id: 'p1',
          nickname: 'Mia',
          avatar: 'fox',
          ageBand: 'preK',
          createdAt: 1000,
          settingsJson: const Value('{"voiceOn":false,"dailyLimitMin":30}'),
        ),
      );
  final service = ProgressService(ProgressDao(db));
  await service.recordResult(
    ActivityResult(
      id: 'r1',
      profileId: 'p1',
      cardId: 'latin_A',
      step: StepType.freeTrace,
      activity: ActivityType.trace,
      stars: 3,
      accuracy: 91,
      durationSec: 40,
      playedAt: DateTime.utc(2026, 12, 9),
    ),
  );
  await service.saveGameLevel('p1', 'shape_sorter', 2);
  await db
      .into(db.screenTime)
      .insert(
        ScreenTimeCompanion.insert(
          profileId: 'p1',
          day: '2026-12-09',
          seconds: const Value(300),
        ),
      );
  await db
      .into(db.artworks)
      .insert(
        ArtworksCompanion.insert(
          id: 'a1',
          profileId: 'p1',
          pageId: const Value('page_latin_A'),
          kind: 'coloring',
          dataJson: '{"fills":{"r1":3}}',
          thumbPng: Uint8List.fromList([137, 80, 78, 71, 0, 255]),
          createdAt: 5,
          updatedAt: 6,
        ),
      );
}

Uint8List zipOf(Map<String, Object> files) {
  final a = Archive();
  files.forEach((name, content) {
    final bytes = content is String
        ? utf8.encode(content)
        : content as List<int>;
    a.addFile(ArchiveFile(name, bytes.length, bytes));
  });
  return Uint8List.fromList(ZipEncoder().encode(a));
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('export then import restores everything on a fresh install', () async {
    final src = memoryDb();
    final dst = memoryDb();
    addTearDown(src.close);
    addTearDown(dst.close);
    await seed(src);

    final bytes = await BackupService(src).export();
    final summary = await BackupService(dst).import(bytes);
    expect(summary.profiles, 1);
    expect(summary.artworks, 1);

    final p = await dst.select(dst.profiles).getSingle();
    expect(p.nickname, 'Mia');
    expect(p.settingsJson, contains('dailyLimitMin'));
    final service = ProgressService(ProgressDao(dst));
    expect(await service.totalStars('p1'), 3);
    expect(await service.stickers('p1'), {'latin_A'});
    expect(await service.stepStars('p1', 'latin_A'), {StepType.freeTrace: 3});
    expect(await service.gameLevel('p1', 'shape_sorter'), 2);
    expect(await ScreenTimeCheck(dst).seconds, 300);
    final art = await dst.select(dst.artworks).getSingle();
    expect(art.pageId, 'page_latin_A');
    expect(art.dataJson, '{"fills":{"r1":3}}');
    expect(art.thumbPng, [137, 80, 78, 71, 0, 255]);
    expect((await dst.select(dst.activityLog).get()).single.id, 'r1');
  });

  test('drawings keep their canvas shape through a backup (ADR-066)', () async {
    final src = memoryDb();
    final dst = memoryDb();
    addTearDown(src.close);
    addTearDown(dst.close);
    await seed(src);
    final repo = ArtworkRepository(ArtworkDao(src));
    final thumb = Uint8List.fromList([137, 80, 78, 71]);
    await repo.saveDrawing(
      profileId: 'p1',
      id: 'd_wide',
      document: const DrawingDocument(background: 'sky', aspect: 1.6),
      thumbPng: thumb,
    );
    // A drawing from an old backup: version 1, no aspect.
    await src
        .into(src.artworks)
        .insert(
          ArtworksCompanion.insert(
            id: 'd_old',
            profileId: 'p1',
            kind: ArtworkRepository.drawingKind,
            dataJson: '{"version":1,"background":"sky","strokes":[]}',
            thumbPng: thumb,
            createdAt: 5,
            updatedAt: 6,
          ),
        );

    await BackupService(dst).import(await BackupService(src).export());
    final back = ArtworkRepository(ArtworkDao(dst));
    expect((await back.loadDrawing('d_wide'))!.aspect, 1.6);
    expect((await back.loadDrawing('d_old'))!.aspect, 1);
  });

  test('import replaces existing children', () async {
    final src = memoryDb();
    final dst = memoryDb();
    addTearDown(src.close);
    addTearDown(dst.close);
    await seed(src);
    await dst
        .into(dst.profiles)
        .insert(
          ProfilesCompanion.insert(
            id: 'old',
            nickname: 'Old',
            avatar: 'bear',
            ageBand: 'kinder',
            createdAt: 1,
          ),
        );
    await BackupService(dst).import(await BackupService(src).export());
    final ids = (await dst.select(dst.profiles).get()).map((p) => p.id);
    expect(ids, ['p1']);
  });

  test('a newer backup is rejected and nothing changes (FR-BAK-02)', () async {
    final db = memoryDb();
    addTearDown(db.close);
    await seed(db);
    final tooNew = zipOf({
      'manifest.json': jsonEncode({
        'app': BackupService.app,
        'schemaVersion': db.schemaVersion + 1,
      }),
      'data.json': '{}',
    });
    await expectLater(
      BackupService(db).import(tooNew),
      throwsA(isA<BackupTooNew>()),
    );
    expect(await db.select(db.profiles).get(), hasLength(1));
  });

  test('garbage, foreign and damaged files are rejected untouched', () async {
    final db = memoryDb();
    addTearDown(db.close);
    await seed(db);
    final service = BackupService(db);

    await expectLater(
      service.import(Uint8List.fromList([1, 2, 3, 4])),
      throwsA(isA<BackupInvalid>()),
    );
    await expectLater(
      service.import(
        zipOf({
          'manifest.json': jsonEncode({'app': 'other', 'schemaVersion': 1}),
          'data.json': '{}',
        }),
      ),
      throwsA(isA<BackupInvalid>()),
    );
    // Right app, but a row is broken: nothing is deleted first.
    await expectLater(
      service.import(
        zipOf({
          'manifest.json': jsonEncode({
            'app': BackupService.app,
            'schemaVersion': db.schemaVersion,
          }),
          'data.json': jsonEncode({
            'profiles': [
              {'id': 'x'},
            ],
          }),
        }),
      ),
      throwsA(isA<BackupInvalid>()),
    );
    expect((await db.select(db.profiles).get()).single.id, 'p1');
  });

  test('markBackedUp records the time for the reminder', () async {
    final db = memoryDb();
    addTearDown(db.close);
    final when = DateTime.utc(2026, 12, 10, 8);
    final service = BackupService(db, now: () => when);
    expect(await service.lastBackupAt(), isNull);
    await service.export();
    expect(
      await service.lastBackupAt(),
      isNull,
    ); // export alone is not a backup
    await service.markBackedUp();
    expect(await service.lastBackupAt(), when);
  });
}

class ScreenTimeCheck {
  ScreenTimeCheck(this.db);

  final AppDatabase db;

  Future<int> get seconds async =>
      (await db.select(db.screenTime).getSingle()).seconds;
}
