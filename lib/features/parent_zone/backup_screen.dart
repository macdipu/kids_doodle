import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/backup/backup_providers.dart';
import 'package:smart_kids_doodle/core/backup/backup_service.dart';
import 'package:smart_kids_doodle/core/progress/progress_providers.dart';

/// Export and import of all data (FR-BAK-01/02). Text is fine here: it is
/// behind the parent gate. The file only goes where the parent sends it.
class BackupScreen extends ConsumerStatefulWidget {
  const BackupScreen({super.key});

  @override
  ConsumerState<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends ConsumerState<BackupScreen> {
  String? _message;
  bool _error = false;
  bool _busy = false;

  void _say(String text, {bool error = false}) {
    if (!mounted) return;
    setState(() {
      _message = text;
      _error = error;
    });
  }

  Future<void> _export() async {
    setState(() => _busy = true);
    try {
      final service = ref.read(backupServiceProvider);
      final bytes = await service.export();
      final d = DateTime.now();
      final name =
          'smart-kids-doodle-${d.year}-'
          '${d.month.toString().padLeft(2, '0')}-'
          '${d.day.toString().padLeft(2, '0')}.zip';
      final saved = await ref.read(backupFilesProvider).save(bytes, name);
      if (saved) {
        await service.markBackedUp();
        ref.invalidate(lastBackupAtProvider);
        _say('Backup saved. Keep the file somewhere safe.');
      } else {
        _say('Nothing was saved.');
      }
    } on Object {
      _say('The backup could not be created.', error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _import() async {
    final bytes = await ref.read(backupFilesProvider).pick();
    if (bytes == null || !mounted) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Restore this backup?'),
        content: const Text(
          'Everything on this device (children, progress, drawings) is '
          'replaced by the backup. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const Key('confirm_restore'),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Restore'),
          ),
        ],
      ),
    );
    if (!(ok ?? false)) return;
    setState(() => _busy = true);
    try {
      final summary = await ref.read(backupServiceProvider).import(bytes);
      // The restored children replace whoever was playing.
      ref.read(activeProfileProvider.notifier).clear();
      _say(
        'Restored ${summary.profiles} '
        '${summary.profiles == 1 ? 'child' : 'children'} and '
        '${summary.artworks} '
        '${summary.artworks == 1 ? 'picture' : 'pictures'}.',
      );
    } on BackupException catch (e) {
      _say(e.message, error: true);
    } on Object {
      _say('The backup could not be restored.', error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final last = ref.watch(lastBackupAtProvider).value;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Backup'),
        leading: IconButton(
          key: const Key('backup_back'),
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.go('/parent'),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'A backup is one file with every child, their progress, stars, '
            'stickers and drawings. It never leaves this device unless you '
            'send it somewhere.',
          ),
          const SizedBox(height: 8),
          Text(
            last == null
                ? 'No backup yet.'
                : 'Last backup: ${last.toLocal().toString().substring(0, 16)}',
            key: const Key('last_backup'),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            key: const Key('backup_export'),
            onPressed: _busy ? null : _export,
            icon: const Icon(Icons.upload_file_rounded),
            label: const Text('Save a backup'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            key: const Key('backup_import'),
            onPressed: _busy ? null : _import,
            icon: const Icon(Icons.download_rounded),
            label: const Text('Restore from a backup'),
          ),
          if (_message != null) ...[
            const SizedBox(height: 16),
            Text(
              _message!,
              key: const Key('backup_message'),
              style: TextStyle(
                color: _error ? Theme.of(context).colorScheme.error : null,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
