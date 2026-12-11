// The stroke editor's one screen (FR-TRC-11, ADR-068). A developer tool:
// it never ships to children, so it uses text freely.
import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/coloring/svg_path_parser.dart';
import 'package:smart_kids_doodle/core/domain/content_models.dart';

import 'editor_painter.dart';
import 'glyph_check.dart';
import 'stroke_edits.dart';
import 'stroke_json.dart';
import 'trace_replay.dart';

/// How the stroke square is laid over the page (see [GlyphFrame]).
enum FrameMode {
  glyphBox('Glyph box (capitals, ADR-058)'),
  fitStrokes('Fit strokes to glyph'),
  page('Whole page');

  FrameMode(this.label);
  final String label;
}

/// What a tap on an empty spot of the board does.
enum EditTool { select, addPoints, newStroke }

/// Size of the board when no page is loaded.
const _blank = Size(1000, 1000);

class EditorScreen extends StatefulWidget {
  const EditorScreen({super.key});

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  StrokeSet _set = emptyStrokeSet('latin_new');
  final _undo = <StrokeSet>[];
  final _redo = <StrokeSet>[];

  List<String> _strokeAssets = const [];
  List<String> _pageAssets = const [];
  String? _strokeAsset;
  String? _pageAsset;

  ColoringPage? _page;
  Glyph? _glyph;
  List<(Path, String?)> _backdrop = const [];

  FrameMode _frameMode = FrameMode.page;
  double _inset = 55;
  GlyphFrame _frame = GlyphFrame.page(_blank);

  int? _selStroke;
  int? _selPoint;
  EditTool _tool = EditTool.select;
  bool _dragging = false;
  bool _dragRecorded = false;

  TraceReplay? _replay;
  ReplayResult? _replayResult;
  Timer? _timer;
  final _tick = ValueNotifier<int>(0);

  String _status = 'Open a stroke set, or start a new one.';
  final _focus = FocusNode();
  final _insetText = TextEditingController(text: '55');

  @override
  void initState() {
    super.initState();
    unawaited(_listAssets());
  }

  @override
  void dispose() {
    _timer?.cancel();
    _tick.dispose();
    _focus.dispose();
    _insetText.dispose();
    super.dispose();
  }

  // -------------------------------------------------------------------------
  // Loading.

  Future<void> _listAssets() async {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    final all = manifest.listAssets()..sort();
    setState(() {
      _strokeAssets = [
        for (final a in all)
          if (RegExp(r'^assets/packs/[^/]+/strokes/[^/]+\.json$').hasMatch(a))
            a,
      ];
      _pageAssets = [
        for (final a in all)
          if (RegExp(r'^assets/packs/[^/]+/pages/[^/]+\.json$').hasMatch(a)) a,
      ];
    });
  }

  Future<void> _openStrokeAsset(String path) async {
    try {
      final set = parseStrokeSet(await rootBundle.loadString(path));
      final page = _pageAssets
          .where((p) => p.endsWith('/page_${set.id}.json'))
          .firstOrNull;
      _strokeAsset = path;
      _load(set, 'Opened $path');
      await _openPageAsset(page, refit: true);
    } on Object catch (e) {
      setState(() => _status = 'Could not read $path: $e');
    }
  }

  Future<void> _openPageAsset(String? path, {bool refit = false}) async {
    if (path == null) {
      setState(() {
        _pageAsset = null;
        _page = null;
        _glyph = null;
        _backdrop = const [];
        _frameMode = FrameMode.page;
        _refit();
      });
      return;
    }
    try {
      final page = ColoringPage.fromJson(
        jsonDecode(await rootBundle.loadString(path)) as Map<String, dynamic>,
      );
      final glyph = Glyph.fromPage(page);
      final glyphIds = {
        for (final r in page.regions)
          if (glyphLabels.contains(r.label)) r.id,
      };
      setState(() {
        _pageAsset = path;
        _page = page;
        _glyph = glyph;
        _backdrop = [
          for (final (i, r) in page.regions.indexed)
            (
              parseSvgPath(r.path),
              // A page without letter regions (a shape) uses its first.
              glyphIds.isEmpty && i == 0 ? 'letter' : r.label,
            ),
        ];
        if (refit) _defaultFrameFor(_set.id);
        _refit();
      });
    } on Object catch (e) {
      setState(() => _status = 'Could not read $path: $e');
    }
  }

  /// The frame the generators used for this kind of set.
  void _defaultFrameFor(String id) {
    final (mode, inset) = switch (id) {
      _ when RegExp(r'^latin_[A-Z]$').hasMatch(id) => (
        FrameMode.glyphBox,
        55.0,
      ),
      _ when id.startsWith('latin_lower_') => (FrameMode.fitStrokes, 52.0),
      _ when RegExp(r'^latin_\d+$').hasMatch(id) => (
        FrameMode.fitStrokes,
        54.0,
      ),
      _ => (FrameMode.fitStrokes, 0.0),
    };
    _frameMode = mode;
    _inset = inset;
    _insetText.text = _fmtInset(inset);
  }

  String _fmtInset(double v) => v == v.roundToDouble() ? '${v.round()}' : '$v';

  /// Recomputes the frame. It stays fixed while points are edited, so a
  /// dragged point does not move the page under it.
  void _refit() {
    final glyph = _glyph;
    final page = _page;
    if (glyph == null || page == null) {
      _frame = GlyphFrame.page(_blank);
      return;
    }
    _frame = switch (_frameMode) {
      FrameMode.glyphBox => GlyphFrame.glyphBox(glyph.body, inset: _inset),
      FrameMode.fitStrokes =>
        _set.strokes.expand((s) => s.points).length < 2
            ? GlyphFrame.glyphBox(glyph.body, inset: _inset)
            : GlyphFrame.fitStrokes(
                glyph.bounds,
                strokeBounds(_set),
                inset: _inset,
              ),
      FrameMode.page => GlyphFrame.page(Size(page.width, page.height)),
    };
  }

  void _load(StrokeSet set, String status) {
    _stopReplay();
    setState(() {
      _set = set;
      _undo.clear();
      _redo.clear();
      _selStroke = set.strokes.isEmpty ? null : 0;
      _selPoint = null;
      _status = status;
      _refit();
    });
  }

  // -------------------------------------------------------------------------
  // Editing.

  void _apply(StrokeSet next, {String? status}) {
    if (identical(next, _set) || next == _set) return;
    _stopReplay();
    setState(() {
      _undo.add(_set);
      _redo.clear();
      _set = next;
      if (status != null) _status = status;
      _clampSelection();
    });
  }

  void _clampSelection() {
    final s = _selStroke;
    if (s == null) return;
    if (s >= _set.strokes.length) {
      _selStroke = _set.strokes.isEmpty ? null : _set.strokes.length - 1;
      _selPoint = null;
    } else if (_selPoint != null &&
        _selPoint! >= _set.strokes[s].points.length) {
      _selPoint = _set.strokes[s].points.length - 1;
    }
  }

  void _undoOne() {
    if (_undo.isEmpty) return;
    _stopReplay();
    setState(() {
      _redo.add(_set);
      _set = _undo.removeLast();
      _clampSelection();
    });
  }

  void _redoOne() {
    if (_redo.isEmpty) return;
    _stopReplay();
    setState(() {
      _undo.add(_set);
      _set = _redo.removeLast();
      _clampSelection();
    });
  }

  /// The point under [screen] (within 12 px), the selected stroke first.
  (int, int)? _hit(Offset screen, BoardView view) {
    (int, int)? best;
    var bestD = 12.0;
    final order = [
      ?_selStroke,
      for (var i = 0; i < _set.strokes.length; i++)
        if (i != _selStroke) i,
    ];
    for (final si in order) {
      for (final (pi, q) in _set.strokes[si].points.indexed) {
        final d = (view.toScreen(q) - screen).distance;
        if (d < bestD) {
          bestD = d;
          best = (si, pi);
        }
      }
    }
    return best;
  }

  void _down(Offset at, BoardView view) {
    _focus.requestFocus();
    final hit = _hit(at, view);
    if (hit != null) {
      setState(() {
        _selStroke = hit.$1;
        _selPoint = hit.$2;
        _dragging = true;
        _dragRecorded = false;
      });
      return;
    }
    final u = view.toUnit(at);
    switch (_tool) {
      case EditTool.select:
        setState(() => _selPoint = null);
      case EditTool.addPoints:
        final s = _selStroke;
        if (s == null) {
          setState(() => _status = 'Select a stroke to add points to.');
          return;
        }
        final at = (_selPoint ?? _set.strokes[s].points.length - 1) + 1;
        _apply(insertPoint(_set, s, at, u));
        setState(() => _selPoint = at);
      case EditTool.newStroke:
        _apply(addStroke(_set, [u]), status: 'New stroke: tap to add points.');
        setState(() {
          _selStroke = _set.strokes.length - 1;
          _selPoint = 0;
          _tool = EditTool.addPoints;
        });
    }
  }

  void _move(Offset at, BoardView view) {
    if (!_dragging || _selStroke == null || _selPoint == null) return;
    final next = movePoint(_set, _selStroke!, _selPoint!, view.toUnit(at));
    _stopReplay();
    setState(() {
      if (!_dragRecorded) {
        _undo.add(_set);
        _redo.clear();
        _dragRecorded = true;
      }
      _set = next;
    });
  }

  KeyEventResult _key(FocusNode node, KeyEvent e) {
    if (e is! KeyDownEvent) return KeyEventResult.ignored;
    final ctrl =
        HardwareKeyboard.instance.isControlPressed ||
        HardwareKeyboard.instance.isMetaPressed;
    final k = e.logicalKey;
    if (k == LogicalKeyboardKey.delete || k == LogicalKeyboardKey.backspace) {
      _deleteSelectedPoint();
    } else if (ctrl && k == LogicalKeyboardKey.keyZ) {
      HardwareKeyboard.instance.isShiftPressed ? _redoOne() : _undoOne();
    } else if (ctrl && k == LogicalKeyboardKey.keyY) {
      _redoOne();
    } else if (k == LogicalKeyboardKey.escape) {
      setState(() => _tool = EditTool.select);
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  void _deleteSelectedPoint() {
    final s = _selStroke;
    final p = _selPoint;
    if (s == null || p == null) return;
    final next = deletePoint(_set, s, p);
    if (identical(next, _set)) {
      setState(
        () => _status =
            'A stroke keeps two points (a dot one); '
            'delete the stroke instead.',
      );
      return;
    }
    _apply(next);
    setState(() => _selPoint = math.max(0, p - 1));
  }

  // -------------------------------------------------------------------------
  // Simulated trace.

  void _simulate() {
    _stopReplay();
    if (_set.strokes.isEmpty) return;
    final replay = TraceReplay(_set);
    setState(() {
      _replay = replay;
      _replayResult = null;
    });
    _timer = Timer.periodic(const Duration(milliseconds: 16), (t) {
      for (var i = 0; i < 3; i++) {
        if (!replay.step()) {
          t.cancel();
          final r = replay.result;
          debugPrint('Simulated trace of ${_set.id}: $r');
          setState(() => _replayResult = r);
          return;
        }
      }
      _tick.value++;
    });
  }

  void _stopReplay() {
    _timer?.cancel();
    _timer = null;
    if (_replay != null || _replayResult != null) {
      _replay = null;
      _replayResult = null;
    }
  }

  // -------------------------------------------------------------------------
  // Files.

  Future<void> _save() async {
    final text = encodeStrokeSet(_set);
    _printJson(text);
    try {
      final uri = await FilePicker.saveFile(
        fileName: '${_set.id}.json',
        bytes: Uint8List.fromList(utf8.encode(text)),
        mimeType: 'application/json',
      );
      setState(
        () => _status = uri == null
            ? 'Save cancelled (the JSON is in the console).'
            : "Saved ${_set.id}.json. Copy it into the pack's strokes/ "
                  'folder and run the validator.',
      );
    } on Object catch (e) {
      setState(() => _status = 'Save failed ($e); the JSON is in the console.');
    }
  }

  void _printJson([String? text]) {
    print(text ?? encodeStrokeSet(_set));
    setState(() => _status = 'Printed ${_set.id}.json to the console.');
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: encodeStrokeSet(_set)));
    setState(() => _status = 'Copied ${_set.id}.json to the clipboard.');
  }

  Future<void> _importFile() async {
    try {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: const ['json'],
      );
      if (file == null) return;
      final text = utf8.decode(await file.readAsBytes());
      _importText(text, file.name);
    } on Object catch (e) {
      setState(() => _status = 'Import failed: $e');
    }
  }

  void _importText(String text, String from) {
    try {
      final set = parseStrokeSet(text);
      _strokeAsset = null;
      _load(set, 'Imported $from');
      final page = _pageAssets
          .where((p) => p.endsWith('/page_${set.id}.json'))
          .firstOrNull;
      if (page != null) unawaited(_openPageAsset(page, refit: true));
    } on Object catch (e) {
      setState(() => _status = 'Not a stroke set: $e');
    }
  }

  Future<void> _pasteDialog() async {
    final text = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Paste stroke-set JSON'),
        content: SizedBox(
          width: 560,
          child: TextField(
            controller: text,
            maxLines: 14,
            style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Load'),
          ),
        ],
      ),
    );
    if (ok ?? false) _importText(text.text, 'pasted JSON');
    text.dispose();
  }

  Future<void> _newDialog() async {
    final id = TextEditingController(text: 'latin_new');
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('New stroke set'),
        content: TextField(
          controller: id,
          decoration: const InputDecoration(
            labelText: 'Id (script prefix: latin_…, bengali_…)',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Create'),
          ),
        ],
      ),
    );
    if ((ok ?? false) && id.text.trim().isNotEmpty) {
      _strokeAsset = null;
      _load(
        emptyStrokeSet(id.text.trim()),
        'New set. Pick a page, then "New stroke" and tap along the glyph.',
      );
      setState(() => _tool = EditTool.newStroke);
    }
    id.dispose();
  }

  // -------------------------------------------------------------------------
  // Layout.

  @override
  Widget build(BuildContext context) {
    final glyph = _glyph;
    final report = glyph == null ? null : checkOnGlyph(_set, glyph, _frame);
    return Scaffold(
      appBar: AppBar(
        title: Text('Stroke editor: ${_set.id}'),
        actions: [
          IconButton(
            tooltip: 'Undo (Ctrl+Z)',
            onPressed: _undo.isEmpty ? null : _undoOne,
            icon: const Icon(Icons.undo),
          ),
          IconButton(
            tooltip: 'Redo (Ctrl+Y)',
            onPressed: _redo.isEmpty ? null : _redoOne,
            icon: const Icon(Icons.redo),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Focus(
        focusNode: _focus,
        autofocus: true,
        onKeyEvent: _key,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(width: 300, child: _filesPanel()),
            const VerticalDivider(width: 1),
            Expanded(child: _board(report)),
            const VerticalDivider(width: 1),
            SizedBox(width: 340, child: _strokesPanel(report)),
          ],
        ),
      ),
    );
  }

  Widget _board(GlyphReport? report) => LayoutBuilder(
    builder: (context, c) {
      final side = math.max<double>(
        100,
        math.min(c.maxWidth, c.maxHeight) - 24,
      );
      final page = _page;
      final view = BoardView(
        _frame,
        page == null ? _blank : Size(page.width, page.height),
        side,
      );
      return Center(
        child: SizedBox.square(
          dimension: side,
          child: Listener(
            onPointerDown: (e) => _down(e.localPosition, view),
            onPointerMove: (e) => _move(e.localPosition, view),
            onPointerUp: (_) => setState(() => _dragging = false),
            child: CustomPaint(
              painter: EditorPainter(
                view: view,
                set: _set,
                backdrop: _backdrop,
                report: report,
                selectedStroke: _selStroke,
                selectedPoint: _selPoint,
                replay: _replay,
                repaint: _tick,
              ),
            ),
          ),
        ),
      );
    },
  );

  Widget _filesPanel() => ListView(
    padding: const EdgeInsets.all(12),
    children: [
      Text('Stroke set', style: Theme.of(context).textTheme.titleSmall),
      DropdownButton<String>(
        isExpanded: true,
        value: _strokeAsset,
        hint: const Text('Open from assets'),
        items: [
          for (final a in _strokeAssets)
            DropdownMenuItem(value: a, child: Text(_short(a))),
        ],
        onChanged: (a) => a == null ? null : _openStrokeAsset(a),
      ),
      Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          OutlinedButton(onPressed: _newDialog, child: const Text('New…')),
          OutlinedButton(
            onPressed: _importFile,
            child: const Text('Import file'),
          ),
          OutlinedButton(
            onPressed: _pasteDialog,
            child: const Text('Paste JSON'),
          ),
        ],
      ),
      const SizedBox(height: 8),
      Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          FilledButton(onPressed: _save, child: const Text('Save file')),
          OutlinedButton(onPressed: _copy, child: const Text('Copy')),
          OutlinedButton(onPressed: _printJson, child: const Text('Print')),
        ],
      ),
      const Divider(height: 24),
      Text('Glyph backdrop', style: Theme.of(context).textTheme.titleSmall),
      DropdownButton<String?>(
        isExpanded: true,
        value: _pageAsset,
        items: [
          const DropdownMenuItem(child: Text('(none)')),
          for (final a in _pageAssets)
            DropdownMenuItem(value: a, child: Text(_short(a))),
        ],
        onChanged: (a) => _openPageAsset(a, refit: a != null),
      ),
      DropdownButton<FrameMode>(
        isExpanded: true,
        value: _frameMode,
        items: [
          for (final m in FrameMode.values)
            DropdownMenuItem(value: m, child: Text(m.label)),
        ],
        onChanged: (m) => setState(() {
          _frameMode = m ?? _frameMode;
          _refit();
        }),
      ),
      Row(
        children: [
          Expanded(
            child: TextField(
              controller: _insetText,
              decoration: const InputDecoration(labelText: 'Inset (page px)'),
              keyboardType: TextInputType.number,
              onSubmitted: (v) => setState(() {
                _inset = double.tryParse(v) ?? _inset;
                _refit();
              }),
            ),
          ),
          const SizedBox(width: 8),
          OutlinedButton(
            onPressed: () => setState(() {
              _inset = double.tryParse(_insetText.text) ?? _inset;
              _refit();
            }),
            child: const Text('Refit'),
          ),
        ],
      ),
      const SizedBox(height: 4),
      Text(
        'Capitals: glyph box, inset 55. Lowercase: fit strokes, inset 52. '
        'Digits: fit strokes, inset 54. The frame stays put while you edit; '
        'press Refit after big changes.',
        style: Theme.of(context).textTheme.bodySmall,
      ),
      const Divider(height: 24),
      Text(_status),
      const SizedBox(height: 12),
      Text(
        'Drag a point to move it. Delete removes the selected point. '
        '"Add points" inserts after the selected point; "New stroke" starts '
        'a stroke where you tap. Ctrl+Z / Ctrl+Y undo and redo.',
        style: Theme.of(context).textTheme.bodySmall,
      ),
    ],
  );

  String _short(String asset) =>
      asset.replaceFirst('assets/packs/', '').replaceFirst('.json', '');

  Widget _strokesPanel(GlyphReport? report) {
    final issues = strokeIssues(_set);
    final result = _replayResult;
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        SegmentedButton<EditTool>(
          segments: const [
            ButtonSegment(value: EditTool.select, label: Text('Select')),
            ButtonSegment(value: EditTool.addPoints, label: Text('Add points')),
            ButtonSegment(value: EditTool.newStroke, label: Text('New stroke')),
          ],
          selected: {_tool},
          onSelectionChanged: (s) => setState(() => _tool = s.first),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            OutlinedButton(
              onPressed: _set.strokes.isEmpty
                  ? null
                  : () => _apply(resampleAll(_set), status: 'Resampled all.'),
              child: const Text('Resample all'),
            ),
            FilledButton.tonal(
              onPressed: _set.strokes.isEmpty ? null : _simulate,
              child: const Text('Simulate trace'),
            ),
          ],
        ),
        const Divider(height: 24),
        Text('Checks', style: Theme.of(context).textTheme.titleSmall),
        if (report == null)
          const Text('No glyph: pick a page to check points against it.')
        else ...[
          _line(
            report.offending.isEmpty,
            report.offending.isEmpty
                ? 'Every point is on the glyph.'
                : '${report.offending.length} point(s) off the glyph (red): '
                      '${report.offending.take(6).map((p) => '${p.stroke + 1}.${p.index + 1}').join(', ')}',
          ),
          _line(
            report.deepRatio >= deepShare,
            '${(report.deepRatio * 100).toStringAsFixed(0)} % well inside '
            '(${defaultMargin.round()} px from the edge; needs '
            '${(deepShare * 100).round()} %; orange rings are near the edge)',
          ),
        ],
        if (issues.isEmpty)
          _line(true, 'Validator rules and 12–40 points: fine.')
        else
          for (final i in issues) _line(false, i),
        if (result != null) _line(result.complete, 'Simulated trace: $result'),
        const Divider(height: 24),
        Text('Strokes', style: Theme.of(context).textTheme.titleSmall),
        for (final (i, s) in _set.strokes.indexed) _strokeRow(i, s),
      ],
    );
  }

  Widget _line(bool ok, String text) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          ok ? Icons.check_circle : Icons.error,
          size: 16,
          color: ok ? Colors.green : Colors.red,
        ),
        const SizedBox(width: 6),
        Expanded(child: Text(text)),
      ],
    ),
  );

  Widget _strokeRow(int i, Stroke s) {
    final color = strokeColors[i % strokeColors.length];
    final selected = i == _selStroke;
    IconButton b(IconData icon, String tip, VoidCallback? f) => IconButton(
      icon: Icon(icon, size: 18),
      tooltip: tip,
      visualDensity: VisualDensity.compact,
      onPressed: f,
    );
    return Material(
      color: selected ? const Color(0x141E88E5) : Colors.transparent,
      child: InkWell(
        onTap: () => setState(() {
          _selStroke = i;
          _selPoint = null;
        }),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(
            children: [
              CircleAvatar(
                radius: 11,
                backgroundColor: color,
                child: Text(
                  '${s.order}',
                  style: const TextStyle(fontSize: 11, color: Colors.white),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(child: Text(s.isDot ? 'dot' : '${s.points.length} pts')),
              b(
                Icons.arrow_upward,
                'Draw earlier',
                i == 0 ? null : () => _moveStroke(i, i - 1),
              ),
              b(
                Icons.arrow_downward,
                'Draw later',
                i == _set.strokes.length - 1
                    ? null
                    : () => _moveStroke(i, i + 1),
              ),
              b(
                Icons.swap_horiz,
                'Reverse direction',
                s.isDot ? null : () => _apply(reverseStroke(_set, i)),
              ),
              b(
                Icons.auto_fix_high,
                'Resample (even, corners kept, 12–40)',
                s.isDot ? null : () => _apply(resampleStroke(_set, i)),
              ),
              b(
                s.isDot ? Icons.timeline : Icons.circle,
                s.isDot ? 'Make a stroke' : 'Make a dot',
                () => _apply(setDot(_set, i, isDot: !s.isDot)),
              ),
              b(
                Icons.add,
                'Insert a point after the selected one',
                s.isDot ? null : () => _insertAfter(i),
              ),
              b(Icons.delete_outline, 'Delete stroke', () {
                _apply(deleteStroke(_set, i));
              }),
            ],
          ),
        ),
      ),
    );
  }

  void _moveStroke(int from, int to) {
    _apply(moveStroke(_set, from, to));
    setState(() => _selStroke = to);
  }

  void _insertAfter(int stroke) {
    final at = stroke == _selStroke && _selPoint != null
        ? _selPoint!
        : _set.strokes[stroke].points.length - 1;
    _apply(splitAfter(_set, stroke, at));
    setState(() {
      _selStroke = stroke;
      _selPoint = at + 1;
    });
  }
}
