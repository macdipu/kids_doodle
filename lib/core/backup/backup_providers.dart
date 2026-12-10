import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:smart_kids_doodle/core/backup/backup_files.dart';
import 'package:smart_kids_doodle/core/backup/backup_service.dart';
import 'package:smart_kids_doodle/core/db/db_providers.dart';

part 'backup_providers.g.dart';

@Riverpod(keepAlive: true)
BackupService backupService(Ref ref) =>
    BackupService(ref.watch(appDatabaseProvider));

@Riverpod(keepAlive: true)
BackupFiles backupFiles(Ref ref) => const PlatformBackupFiles();

/// When the parent last saved a backup, or null if never.
@riverpod
Future<DateTime?> lastBackupAt(Ref ref) =>
    ref.watch(backupServiceProvider).lastBackupAt();

/// Days after which the web app nudges the parent to back up (FR-BAK-03).
const backupReminderDays = 14;

/// True when the Parent Zone should remind the parent to back up. Browsers
/// can clear site data, so only the web build reminds.
bool needsBackupReminder(
  DateTime? lastBackup,
  DateTime now, {
  bool isWeb = kIsWeb,
}) {
  if (!isWeb) return false;
  return lastBackup == null ||
      now.difference(lastBackup).inDays >= backupReminderDays;
}
