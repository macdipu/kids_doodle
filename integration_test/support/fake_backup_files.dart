import 'package:flutter/foundation.dart';
import 'package:smart_kids_doodle/core/backup/backup_files.dart';

/// Stands in for the share sheet and the file picker, which are OS screens
/// a test cannot drive. The backup itself is made and read by the real
/// `BackupService`.
class FakeBackupFiles implements BackupFiles {
  Uint8List? saved;
  String? savedName;

  @override
  Future<bool> save(
    Uint8List bytes,
    String fileName, {
    String mimeType = 'application/zip',
  }) async {
    saved = bytes;
    savedName = fileName;
    return true;
  }

  @override
  Future<Uint8List?> pick() async => saved;
}
