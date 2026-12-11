// Stroke editor: a developer tool for authoring stroke sets (FR-TRC-11,
// ADR-068). It is a separate entry point that reuses the app's stroke-set
// model, page path parser and TraceSession; nothing in lib/ imports it, so
// it never ships in the app. It reads the packs the app bundles.
//
//   flutter run -d chrome -t tool/stroke_editor/main.dart
//
// See docs/TRACING_ENGINE.md → Stroke editor.
import 'package:material_ui/material_ui.dart';

import 'editor_screen.dart';

void main() => runApp(const StrokeEditorApp());

class StrokeEditorApp extends StatelessWidget {
  const StrokeEditorApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Stroke editor',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorSchemeSeed: const Color(0xFF1E88E5),
      visualDensity: VisualDensity.compact,
    ),
    home: const EditorScreen(),
  );
}
