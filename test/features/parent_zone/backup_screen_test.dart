import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/backup/backup_files.dart';
import 'package:smart_kids_doodle/core/backup/backup_providers.dart';
import 'package:smart_kids_doodle/core/backup/backup_service.dart';
import 'package:smart_kids_doodle/core/db/app_database.dart';
import 'package:smart_kids_doodle/core/db/db_providers.dart';
import 'package:smart_kids_doodle/features/parent_zone/backup_screen.dart';

class FakeFiles implements BackupFiles {
  Uint8List? saved;
  String? savedName;
  Uint8List? toPick;
  bool saveResult = true;

  @override
  Future<bool> save(
    Uint8List bytes,
    String fileName, {
    String mimeType = 'application/zip',
  }) async {
    if (saveResult) {
      saved = bytes;
      savedName = fileName;
    }
    return saveResult;
  }

  @override
  Future<Uint8List?> pick() async => toPick;
}

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  test('web reminder: only on web, never backed up or 14+ days ago', () {
    final now = DateTime.utc(2026, 12, 10);
    expect(needsBackupReminder(null, now, isWeb: false), isFalse);
    expect(needsBackupReminder(null, now, isWeb: true), isTrue);
    expect(
      needsBackupReminder(
        now.subtract(const Duration(days: 13)),
        now,
        isWeb: true,
      ),
      isFalse,
    );
    expect(
      needsBackupReminder(
        now.subtract(const Duration(days: 14)),
        now,
        isWeb: true,
      ),
      isTrue,
    );
  });

  testWidgets('save then restore a backup; a bad file shows a notice', (
    tester,
  ) async {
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
    final files = FakeFiles();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          backupFilesProvider.overrideWithValue(files),
        ],
        child: const MaterialApp(home: BackupScreen()),
      ),
    );
    await settle(tester);
    expect(find.text('No backup yet.'), findsOneWidget);

    await tester.tap(find.byKey(const Key('backup_export')));
    await settle(tester);
    expect(files.saved, isNotNull);
    expect(files.savedName, endsWith('.zip'));
    expect(find.textContaining('Backup saved'), findsOneWidget);
    expect(find.textContaining('Last backup:'), findsOneWidget);

    // Change the data, then restore the saved backup.
    await db.delete(db.profiles).go();
    files.toPick = files.saved;
    await tester.tap(find.byKey(const Key('backup_import')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('confirm_restore')));
    await settle(tester);
    expect(find.textContaining('Restored 1 child'), findsOneWidget);
    final back = await tester.runAsync(() => db.select(db.profiles).get());
    expect(back!.single.nickname, 'Mia');

    // A file that is not a backup: parent notice, data unchanged.
    files.toPick = Uint8List.fromList([9, 9, 9]);
    await tester.tap(find.byKey(const Key('backup_import')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('confirm_restore')));
    await settle(tester);
    expect(find.textContaining('not a valid'), findsOneWidget);
    expect(
      await tester.runAsync(() => db.select(db.profiles).get()),
      hasLength(1),
    );
  });

  testWidgets('a cancelled share does not count as a backup', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final files = FakeFiles()..saveResult = false;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          backupFilesProvider.overrideWithValue(files),
        ],
        child: const MaterialApp(home: BackupScreen()),
      ),
    );
    await settle(tester);
    await tester.tap(find.byKey(const Key('backup_export')));
    await settle(tester);
    expect(find.text('Nothing was saved.'), findsOneWidget);
    expect(find.text('No backup yet.'), findsOneWidget);
    expect(
      await tester.runAsync(() => BackupService(db).lastBackupAt()),
      isNull,
    );
  });
}
