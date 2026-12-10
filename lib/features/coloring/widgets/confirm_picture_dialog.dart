import 'package:material_ui/material_ui.dart';

/// Icon-only confirmation (green tick / red cross) so a child who cannot read
/// can answer it. Resolves to true for the tick.
Future<bool> confirmWithPicture(BuildContext context, IconData question) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => Dialog(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(question, size: 96),
            const SizedBox(height: 24),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 96,
                  height: 80,
                  child: IconButton.filled(
                    key: const Key('confirm_no'),
                    style: IconButton.styleFrom(backgroundColor: Colors.red),
                    iconSize: 52,
                    onPressed: () => Navigator.pop(context, false),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ),
                const SizedBox(width: 24),
                SizedBox(
                  width: 96,
                  height: 80,
                  child: IconButton.filled(
                    key: const Key('confirm_yes'),
                    style: IconButton.styleFrom(backgroundColor: Colors.green),
                    iconSize: 52,
                    onPressed: () => Navigator.pop(context, true),
                    icon: const Icon(Icons.check_rounded),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
  return ok ?? false;
}
