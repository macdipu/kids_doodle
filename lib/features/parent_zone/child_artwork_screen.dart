import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/artwork/artwork_export.dart';
import 'package:smart_kids_doodle/core/artwork/artwork_providers.dart';
import 'package:smart_kids_doodle/core/artwork/artwork_repository.dart';
import 'package:smart_kids_doodle/core/backup/backup_providers.dart';
import 'package:smart_kids_doodle/core/content/content_providers.dart';
import 'package:smart_kids_doodle/core/progress/progress_providers.dart';

/// A child's saved pictures, for the parent: save one as a large PNG
/// (FR-PAR-05) or delete it. Behind the parent gate.
class ChildArtworkScreen extends ConsumerStatefulWidget {
  const ChildArtworkScreen({required this.profileId, super.key});

  final String profileId;

  @override
  ConsumerState<ChildArtworkScreen> createState() => _ChildArtworkScreenState();
}

class _ChildArtworkScreenState extends ConsumerState<ChildArtworkScreen> {
  String? _message;

  Future<void> _export(ArtworkSummary a) async {
    setState(() => _message = null);
    try {
      final content = await ref.read(contentRepositoryProvider.future);
      final png = await renderArtworkPng(
        ref.read(artworkRepositoryProvider),
        content,
        a.id,
      );
      if (png == null) {
        setState(() => _message = 'This picture could not be saved.');
        return;
      }
      final saved = await ref
          .read(backupFilesProvider)
          .save(
            png,
            a.pageId == null
                ? 'drawing-${a.id}.png'
                : 'coloring-${a.pageId}.png',
            mimeType: 'image/png',
          );
      if (mounted) {
        setState(() => _message = saved ? 'Picture saved.' : null);
      }
    } on Object catch (e) {
      debugPrint('Exporting artwork failed: $e');
      if (mounted) {
        setState(() => _message = 'This picture could not be saved.');
      }
    }
  }

  Future<void> _delete(ArtworkSummary a) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete this picture?'),
        content: const Text('It cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const Key('confirm_delete_art'),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (!(ok ?? false)) return;
    await ref.read(artworkRepositoryProvider).delete(a.id);
    ref
      ..invalidate(childArtworkProvider(widget.profileId))
      ..invalidate(galleryProvider);
  }

  @override
  Widget build(BuildContext context) {
    final name = (ref.watch(profilesProvider).value ?? const [])
        .where((p) => p.id == widget.profileId)
        .firstOrNull
        ?.nickname;
    final art = ref.watch(childArtworkProvider(widget.profileId));
    return Scaffold(
      appBar: AppBar(
        title: Text(name == null ? 'Pictures' : "$name's pictures"),
        leading: IconButton(
          key: const Key('art_back'),
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.go('/parent/child/${widget.profileId}'),
        ),
      ),
      body: art.when(
        loading: () => const SizedBox.shrink(),
        error: (_, _) => const Center(child: Text('Could not load pictures.')),
        data: (list) => list.isEmpty
            ? const Center(child: Text('No saved pictures yet.'))
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (_message != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(_message!, key: const Key('art_message')),
                    ),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      for (final a in list)
                        SizedBox(
                          width: 180,
                          child: Card(
                            clipBehavior: Clip.antiAlias,
                            child: Column(
                              children: [
                                Image.memory(
                                  a.thumbPng,
                                  height: 150,
                                  fit: BoxFit.cover,
                                  gaplessPlayback: true,
                                  errorBuilder: (_, _, _) =>
                                      const SizedBox(height: 150),
                                ),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  children: [
                                    IconButton(
                                      key: Key('export_${a.id}'),
                                      tooltip: 'Save as picture',
                                      icon: const Icon(Icons.ios_share_rounded),
                                      onPressed: () => _export(a),
                                    ),
                                    IconButton(
                                      key: Key('delete_${a.id}'),
                                      tooltip: 'Delete',
                                      icon: const Icon(
                                        Icons.delete_outline_rounded,
                                      ),
                                      onPressed: () => _delete(a),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
      ),
    );
  }
}
