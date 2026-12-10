import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:share_plus/share_plus.dart';

/// Hands a backup to the parent and reads one back. Behind an interface so
/// tests need no platform. Nothing here uses the network: the parent picks
/// where the file goes (share sheet, download) and which file to restore.
abstract class BackupFiles {
  /// Lets the parent save or send [bytes]. Returns true if the file was
  /// handed over (false when cancelled).
  Future<bool> save(
    Uint8List bytes,
    String fileName, {
    String mimeType = 'application/zip',
  });

  /// Lets the parent choose a backup file. Null when cancelled.
  Future<Uint8List?> pick();
}

class PlatformBackupFiles implements BackupFiles {
  const PlatformBackupFiles();

  @override
  Future<bool> save(
    Uint8List bytes,
    String fileName, {
    String mimeType = 'application/zip',
  }) async {
    try {
      final result = await SharePlus.instance.share(
        ShareParams(
          files: [XFile.fromData(bytes, mimeType: mimeType)],
          fileNameOverrides: [fileName],
          subject: 'Smart Kids Doodle',
        ),
      );
      return result.status != ShareResultStatus.dismissed;
    } on Object catch (e) {
      debugPrint('Sharing the backup failed: $e');
      return false;
    }
  }

  @override
  Future<Uint8List?> pick() async {
    try {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: const ['zip'],
      );
      return await file?.readAsBytes();
    } on Object catch (e) {
      debugPrint('Picking a backup failed: $e');
      return null;
    }
  }
}
