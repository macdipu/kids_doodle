import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/backup/backup_providers.dart';
import 'package:smart_kids_doodle/core/content/content_providers.dart';
import 'package:smart_kids_doodle/core/print/tracing_sheet_layout.dart';
import 'package:smart_kids_doodle/core/print/tracing_sheet_pdf.dart';
import 'package:smart_kids_doodle/core/print/tracing_sheet_sets.dart';
import 'package:smart_kids_doodle/core/progress/progress_providers.dart';

/// Parent Zone → Print tracing sheets (FR-PAR-06): pick a set, paper and
/// optionally a child's name; the PDF is made on the device and handed to
/// the share sheet / download, where the parent can print or save it.
class PrintSheetsScreen extends ConsumerStatefulWidget {
  const PrintSheetsScreen({super.key});

  @override
  ConsumerState<PrintSheetsScreen> createState() => _PrintSheetsScreenState();
}

class _PrintSheetsScreenState extends ConsumerState<PrintSheetsScreen> {
  TracingSheetSet _set = TracingSheetSet.uppercase;
  SheetPaper _paper = SheetPaper.a4;
  String? _childId;
  bool _busy = false;
  String? _message;

  Future<void> _generate() async {
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      final content = await ref.read(contentRepositoryProvider.future);
      final glyphs = tracingSheetGlyphs(content, _set);
      if (glyphs.isEmpty) {
        setState(() => _message = 'There is nothing to print in this set.');
        return;
      }
      final name = (ref.read(profilesProvider).value ?? const [])
          .where((p) => p.id == _childId)
          .firstOrNull
          ?.nickname;
      final pdf = await buildTracingSheetPdf(
        TracingSheetRequest(
          title: 'Tracing - ${_set.label}',
          glyphs: glyphs,
          childName: name,
          paper: _paper,
          midline: _set.midline,
        ),
      );
      final saved = await ref
          .read(backupFilesProvider)
          .save(pdf, 'tracing-${_set.name}.pdf', mimeType: 'application/pdf');
      if (mounted) {
        setState(() => _message = saved ? 'Sheets ready.' : null);
      }
    } on Object catch (e) {
      debugPrint('Making tracing sheets failed: $e');
      if (mounted) {
        setState(() => _message = 'The sheets could not be made.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profiles = ref.watch(profilesProvider).value ?? const [];
    final title = Theme.of(context).textTheme.titleMedium;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Print tracing sheets'),
        leading: IconButton(
          key: const Key('print_back'),
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.go('/parent'),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Each row shows one card to trace over, with fading guides '
            'and a space to write it alone. The file is made on this '
            'device; print it or save it from the share sheet.',
          ),
          const SizedBox(height: 16),
          Text('What to practise', style: title),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final s in TracingSheetSet.values)
                ChoiceChip(
                  key: Key('print_set_${s.name}'),
                  label: Text(s.label),
                  selected: _set == s,
                  onSelected: (_) => setState(() => _set = s),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text('Paper', style: title),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final p in SheetPaper.values)
                ChoiceChip(
                  key: Key('print_paper_${p.name}'),
                  label: Text(p == SheetPaper.a4 ? 'A4' : 'Letter'),
                  selected: _paper == p,
                  onSelected: (_) => setState(() => _paper = p),
                ),
            ],
          ),
          if (profiles.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text('Name on the sheet', style: title),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  key: const Key('print_child_none'),
                  label: const Text('Leave blank'),
                  selected: _childId == null,
                  onSelected: (_) => setState(() => _childId = null),
                ),
                for (final p in profiles)
                  ChoiceChip(
                    key: Key('print_child_${p.id}'),
                    label: Text(p.nickname),
                    selected: _childId == p.id,
                    onSelected: (_) => setState(() => _childId = p.id),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 24),
          FilledButton.icon(
            key: const Key('print_generate'),
            onPressed: _busy ? null : _generate,
            icon: _busy
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.print_rounded),
            label: const Text('Make PDF'),
          ),
          if (_message != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(_message!, key: const Key('print_message')),
            ),
        ],
      ),
    );
  }
}
