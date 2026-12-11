// Converts a simple region SVG into coloring-page JSON (docs/CONTENT_SPEC.md
// → Coloring page; FR-TRC-11, ADR-068). Pure Dart, no packages.
//
// Usage:
//   dart run tool/svg_to_page.dart <in.svg> [<out.json>]
//       [--id page_x] [--theme letters] [--size 1024]
//
// Without <out.json> the page is printed. --id defaults to the output (or
// input) file name. The page is validated with the content validator's own
// page checks; on any error nothing is written and the exit code is 1.
//
// The SVG: every <path>, <polygon>, <rect>, <circle> or <ellipse> with an
// `id` is a region, in document order (later regions are drawn on top, so
// a counter comes after its letter). The region's label is its
// `data-label`, else its id less a trailing number (`counter_2` →
// `counter`). Its hex `fill` (attribute or style) goes into the palette and
// becomes its `targetColor`; a region without one has no target colour.
// An element with id `outline` is the outline path instead of a region;
// without one the outline is every region's path. Path data may use any
// command (relative, H/V, S/T and arcs are converted to absolute M L C Q
// Z); each subpath is closed. Coordinates are scaled so the viewBox's
// longer side is --size px. Transforms, <use> and text are not supported:
// flatten them in the drawing program first.
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'validate_content.dart' as validator;

/// A converted page, or the reasons it could not be made.
typedef SvgPageResult = ({
  Map<String, dynamic>? page,
  List<String> errors,
  List<String> warnings,
});

/// [svg] as page JSON with id [id]. The page is checked with the content
/// validator's page rules; any error leaves `page` null.
SvgPageResult svgToPage(
  String svg, {
  required String id,
  String theme = 'letters',
  double size = 1024,
}) {
  final errors = <String>[];
  final warnings = <String>[];
  SvgPageResult fail([String? why]) {
    if (why != null) errors.add(why);
    return (page: null, errors: errors, warnings: warnings);
  }

  // Comments, metadata and definitions are not drawn.
  var doc = svg.replaceAll(RegExp(r'<!--[\s\S]*?-->'), '');
  for (final tag in [
    'defs',
    'metadata',
    'title',
    'desc',
    'clipPath',
    'mask',
    'symbol',
    'pattern',
    'linearGradient',
    'radialGradient',
    'style',
  ]) {
    doc = doc.replaceAll(RegExp('<$tag\\b[\\s\\S]*?</$tag>'), '');
  }

  final root = RegExp(r'<svg\b([^>]*)>').firstMatch(doc);
  if (root == null) return fail('no <svg> element');
  final rootAttrs = _attrs(root[1]!);
  final List<double> box;
  if (rootAttrs['viewBox'] case final vb?) {
    box = _numbers(vb);
    if (box.length != 4 || box[2] <= 0 || box[3] <= 0) {
      return fail('bad viewBox "$vb"');
    }
  } else {
    final w = double.tryParse((rootAttrs['width'] ?? '').replaceAll('px', ''));
    final h = double.tryParse((rootAttrs['height'] ?? '').replaceAll('px', ''));
    if (w == null || h == null) {
      return fail('<svg> needs a viewBox or width and height');
    }
    box = [0, 0, w, h];
  }
  final scale = size / math.max(box[2], box[3]);
  final width = (box[2] * scale).round();
  final height = (box[3] * scale).round();
  _Pt map(_Pt p) => ((p.$1 - box[0]) * scale, (p.$2 - box[1]) * scale);

  final regions = <Map<String, dynamic>>[];
  final palette = <String>[];
  String? outline;
  final ids = <String>{};
  final tags = RegExp(
    r'<(/?)(svg|g|path|polygon|polyline|rect|circle|ellipse|line|use|text|image)\b([^>]*?)(/?)>',
  );
  for (final m in tags.allMatches(doc)) {
    final closing = m[1] == '/';
    final name = m[2]!;
    if (closing) continue;
    final a = _attrs(m[3]!);
    if (a.containsKey('transform')) {
      errors.add('<$name${_idOf(a)}> has a transform; flatten it first');
      continue;
    }
    if (name == 'svg' || name == 'g') continue;
    if (const {'use', 'text', 'image', 'line', 'polyline'}.contains(name)) {
      errors.add('<$name${_idOf(a)}> is not supported (draw closed shapes)');
      continue;
    }
    final elementId = a['id'];
    if (elementId == null || elementId.isEmpty) {
      errors.add('a <$name> has no id');
      continue;
    }
    if (!ids.add(elementId)) {
      errors.add('duplicate id "$elementId"');
      continue;
    }
    final String d;
    try {
      d = _toPageData(_shapeData(name, a), map);
    } on FormatException catch (e) {
      errors.add('#$elementId: ${e.message}');
      continue;
    }
    if (elementId == 'outline') {
      outline = d;
      continue;
    }
    final region = <String, dynamic>{'id': 'r${regions.length + 1}', 'path': d};
    final fill = _fillOf(a);
    final color = fill == null ? null : _hex(fill);
    if (fill != null && fill != 'none' && color == null) {
      warnings.add('#$elementId: fill "$fill" is not a hex colour; ignored');
    }
    if (color != null) {
      if (!palette.contains(color)) palette.add(color);
      region['targetColor'] = palette.indexOf(color);
    }
    region['label'] =
        a['data-label'] ?? elementId.replaceFirst(RegExp(r'[-_]?\d+$'), '');
    regions.add(region);
  }
  if (regions.isEmpty) errors.add('no regions (shapes with an id)');
  if (errors.isNotEmpty) return fail();

  final page = <String, dynamic>{
    'id': id,
    'theme': theme,
    'width': width,
    'height': height,
    'outlinePath': outline ?? regions.map((r) => r['path']).join(' '),
    'regions': regions,
    'palette': palette,
  };

  // The content validator's page rules (closed, in the canvas, ≥ 44 px, no
  // keyhole seams, palette). It names the file; give it the page's name.
  final before = validator.errors.length;
  final warnedBefore = validator.warnings.length;
  validator.validatePage(File('$id.json'), page);
  errors.addAll(validator.errors.sublist(before));
  warnings.addAll(validator.warnings.sublist(warnedBefore));
  validator.errors.removeRange(before, validator.errors.length);
  validator.warnings.removeRange(warnedBefore, validator.warnings.length);
  return errors.isEmpty
      ? (page: page, errors: errors, warnings: warnings)
      : fail();
}

void main(List<String> args) {
  String? opt(String name) {
    final i = args.indexOf('--$name');
    return i >= 0 && i + 1 < args.length ? args[i + 1] : null;
  }

  final positional = <String>[];
  for (var i = 0; i < args.length; i++) {
    if (args[i].startsWith('--')) {
      i++;
    } else {
      positional.add(args[i]);
    }
  }
  if (positional.isEmpty) {
    stderr.writeln(
      'usage: dart run tool/svg_to_page.dart <in.svg> [<out.json>] '
      '[--id page_x] [--theme letters] [--size 1024]',
    );
    exit(64);
  }
  final input = File(positional.first);
  final out = positional.length > 1 ? File(positional[1]) : null;
  String base(String path) => path
      .split(RegExp(r'[/\\]'))
      .last
      .replaceFirst(RegExp(r'\.(json|svg)$'), '');
  final id = opt('id') ?? base((out ?? input).path);
  final result = svgToPage(
    input.readAsStringSync(),
    id: id,
    theme: opt('theme') ?? 'letters',
    size: double.parse(opt('size') ?? '1024'),
  );
  for (final w in result.warnings) {
    stderr.writeln('WARN  $w');
  }
  for (final e in result.errors) {
    stderr.writeln('ERROR $e');
  }
  final page = result.page;
  if (page == null) exit(1);
  final json = '${const JsonEncoder.withIndent('  ').convert(page)}\n';
  if (out == null) {
    stdout.write(json);
  } else {
    out.writeAsStringSync(json);
    stdout.writeln(
      'Wrote ${out.path}: ${(page['regions'] as List).length} regions, '
      '${(page['palette'] as List).length} colours',
    );
  }
}

// ---------------------------------------------------------------------------
// Attributes and colours.

typedef _Pt = (double, double);

Map<String, String> _attrs(String s) => {
  for (final m in RegExp(
    r'''([\w:-]+)\s*=\s*(?:"([^"]*)"|'([^']*)')''',
  ).allMatches(s))
    m[1]!: m[2] ?? m[3]!,
};

String _idOf(Map<String, String> a) =>
    a['id'] == null ? '' : ' id="${a['id']}"';

List<double> _numbers(String s) => [
  for (final m in _number.allMatches(s)) double.parse(m[0]!),
];

final _number = RegExp(r'[-+]?(?:\d+\.?\d*|\.\d+)(?:[eE][-+]?\d+)?');

/// The fill from a `style` declaration or the `fill` attribute.
String? _fillOf(Map<String, String> a) {
  final style = a['style'];
  if (style != null) {
    final m = RegExp(r'(?:^|;)\s*fill\s*:\s*([^;]+)').firstMatch(style);
    if (m != null) return m[1]!.trim();
  }
  return a['fill']?.trim();
}

/// `#abc` or `#aabbcc` as `#AABBCC`; null for anything else.
String? _hex(String c) {
  final m = RegExp(r'^#([0-9a-fA-F]{3}|[0-9a-fA-F]{6})$').firstMatch(c);
  if (m == null) return null;
  var h = m[1]!;
  if (h.length == 3) h = h.split('').map((x) => '$x$x').join();
  return '#${h.toUpperCase()}';
}

// ---------------------------------------------------------------------------
// Shapes to path data.

/// SVG path data for a shape element.
String _shapeData(String name, Map<String, String> a) {
  double n(String k) {
    final v = double.tryParse((a[k] ?? '0').replaceAll('px', ''));
    if (v == null) throw FormatException('bad $k "${a[k]}"');
    return v;
  }

  switch (name) {
    case 'path':
      return a['d'] ?? (throw const FormatException('<path> has no d'));
    case 'polygon':
      final p = _numbers(a['points'] ?? '');
      if (p.length < 6 || p.length.isOdd) {
        throw const FormatException('polygon needs 3 or more points');
      }
      return 'M ${p.join(' ')} Z';
    case 'rect':
      final (x, y, w, h) = (n('x'), n('y'), n('width'), n('height'));
      if (w <= 0 || h <= 0) throw const FormatException('empty rect');
      return 'M $x $y H ${x + w} V ${y + h} H $x Z';
    case 'circle' || 'ellipse':
      final cx = n('cx');
      final cy = n('cy');
      final rx = name == 'circle' ? n('r') : n('rx');
      final ry = name == 'circle' ? n('r') : n('ry');
      if (rx <= 0 || ry <= 0) throw FormatException('empty $name');
      return 'M ${cx + rx} $cy A $rx $ry 0 1 1 ${cx - rx} $cy '
          'A $rx $ry 0 1 1 ${cx + rx} $cy Z';
  }
  throw FormatException('<$name> is not supported');
}

/// One absolute segment in page px.
sealed class _Seg;

class _Move extends _Seg {
  _Move(this.p);
  final _Pt p;
}

class _Line extends _Seg {
  _Line(this.p);
  final _Pt p;
}

class _Cubic extends _Seg {
  _Cubic(this.c1, this.c2, this.p);
  final _Pt c1;
  final _Pt c2;
  final _Pt p;
}

class _Quad extends _Seg {
  _Quad(this.c, this.p);
  final _Pt c;
  final _Pt p;
}

class _Close extends _Seg;

/// Any SVG path data as absolute `M L C Q Z`, mapped by [map], every
/// subpath closed. Throws [FormatException] on bad data.
String _toPageData(String d, _Pt Function(_Pt) map) {
  final parts = <String>[];
  var open = false;
  String f(_Pt p) {
    final q = map(p);
    return '${_fmt(q.$1)} ${_fmt(q.$2)}';
  }

  for (final s in _parsePathData(d)) {
    switch (s) {
      case _Move(:final p):
        if (open) parts.add('Z');
        parts.add('M${f(p)}');
        open = true;
      case _Line(:final p):
        parts.add('L${f(p)}');
      case _Cubic(:final c1, :final c2, :final p):
        parts.add('C${f(c1)} ${f(c2)} ${f(p)}');
      case _Quad(:final c, :final p):
        parts.add('Q${f(c)} ${f(p)}');
      case _Close():
        if (open) parts.add('Z');
        open = false;
    }
  }
  if (open) parts.add('Z');
  return parts.join(' ');
}

/// [v] to at most one decimal, without a trailing `.0` (the page parser
/// reads `-?\d+(\.\d+)?`).
String _fmt(double v) {
  final r = (v * 10).round() / 10;
  final s = r == r.roundToDouble() ? '${r.round()}' : r.toStringAsFixed(1);
  return s == '-0' ? '0' : s;
}

/// SVG path data as absolute segments (relative commands, H/V, S/T and
/// arcs converted).
List<_Seg> _parsePathData(String d) {
  final tokens = _pathToken.allMatches(d).map((m) => m[0]!).toList();
  final leftover = d
      .replaceAll(_pathToken, '')
      .replaceAll(RegExp(r'[\s,]'), '');
  if (leftover.isNotEmpty) {
    throw FormatException('unexpected "$leftover" in path data');
  }
  final segs = <_Seg>[];
  var i = 0;
  var cur = (0.0, 0.0);
  var start = (0.0, 0.0);
  _Pt? lastCubic; // second control point of the last C/S
  _Pt? lastQuad; // control point of the last Q/T
  String? cmd;

  bool isNum() => i < tokens.length && double.tryParse(tokens[i]) != null;
  double n() {
    if (!isNum()) throw FormatException('missing number after $cmd');
    return double.parse(tokens[i++]);
  }

  /// A flag of an arc: a lone 0 or 1, which may be run together with the
  /// next number (`a10 10 0 01 20 0`).
  bool flag() {
    if (i >= tokens.length) throw const FormatException('missing arc flag');
    final t = tokens[i];
    if (t == '0' || t == '1') {
      i++;
      return t == '1';
    }
    if (RegExp(r'^[01]\d').hasMatch(t)) {
      tokens[i] = t.substring(1);
      return t[0] == '1';
    }
    throw FormatException('bad arc flag "$t"');
  }

  while (i < tokens.length) {
    if (!isNum()) {
      cmd = tokens[i++];
    } else if (cmd == null) {
      throw const FormatException('path data must start with M');
    }
    final rel = cmd.toLowerCase() == cmd;
    _Pt pt() {
      final x = n();
      final y = n();
      return rel ? (cur.$1 + x, cur.$2 + y) : (x, y);
    }

    switch (cmd.toUpperCase()) {
      case 'M':
        cur = pt();
        start = cur;
        segs.add(_Move(cur));
        lastCubic = lastQuad = null;
        cmd = rel ? 'l' : 'L'; // further pairs are line-tos
      case 'L':
        cur = pt();
        segs.add(_Line(cur));
        lastCubic = lastQuad = null;
      case 'H':
        final x = n();
        cur = (rel ? cur.$1 + x : x, cur.$2);
        segs.add(_Line(cur));
        lastCubic = lastQuad = null;
      case 'V':
        final y = n();
        cur = (cur.$1, rel ? cur.$2 + y : y);
        segs.add(_Line(cur));
        lastCubic = lastQuad = null;
      case 'C':
        final c1 = pt();
        final c2 = pt();
        final p = pt();
        segs.add(_Cubic(c1, c2, p));
        cur = p;
        lastCubic = c2;
        lastQuad = null;
      case 'S':
        final c1 = lastCubic == null
            ? cur
            : (2 * cur.$1 - lastCubic.$1, 2 * cur.$2 - lastCubic.$2);
        final c2 = pt();
        final p = pt();
        segs.add(_Cubic(c1, c2, p));
        cur = p;
        lastCubic = c2;
        lastQuad = null;
      case 'Q':
        final c = pt();
        final p = pt();
        segs.add(_Quad(c, p));
        cur = p;
        lastQuad = c;
        lastCubic = null;
      case 'T':
        final c = lastQuad == null
            ? cur
            : (2 * cur.$1 - lastQuad.$1, 2 * cur.$2 - lastQuad.$2);
        final p = pt();
        segs.add(_Quad(c, p));
        cur = p;
        lastQuad = c;
        lastCubic = null;
      case 'A':
        final rx = n().abs();
        final ry = n().abs();
        final rot = n();
        final large = flag();
        final sweep = flag();
        final p = pt();
        segs.addAll(_arc(cur, p, rx, ry, rot, large: large, sweep: sweep));
        cur = p;
        lastCubic = lastQuad = null;
      case 'Z':
        segs.add(_Close());
        cur = start;
        lastCubic = lastQuad = null;
        // A number right after Z is an error, not a repeat.
        if (isNum()) throw const FormatException('number after Z');
      default:
        throw FormatException('unknown command "$cmd"');
    }
  }
  if (segs.isEmpty || segs.first is! _Move) {
    throw const FormatException('path data must start with M');
  }
  return segs;
}

final _pathToken = RegExp(
  r'[MmLlHhVvCcSsQqTtAaZz]|[-+]?(?:\d+\.?\d*|\.\d+)(?:[eE][-+]?\d+)?',
);

/// An elliptical arc as cubic Béziers (SVG implementation notes, F.6).
List<_Seg> _arc(
  _Pt from,
  _Pt to,
  double radiusX,
  double radiusY,
  double rotDeg, {
  required bool large,
  required bool sweep,
}) {
  if (from == to) return [];
  if (radiusX == 0 || radiusY == 0) return [_Line(to)];
  var rx = radiusX;
  var ry = radiusY;
  final phi = rotDeg * math.pi / 180;
  final cosP = math.cos(phi);
  final sinP = math.sin(phi);
  final dx = (from.$1 - to.$1) / 2;
  final dy = (from.$2 - to.$2) / 2;
  final x1 = cosP * dx + sinP * dy;
  final y1 = -sinP * dx + cosP * dy;
  final lambda = (x1 * x1) / (rx * rx) + (y1 * y1) / (ry * ry);
  if (lambda > 1) {
    rx *= math.sqrt(lambda);
    ry *= math.sqrt(lambda);
  }
  final top = rx * rx * ry * ry - rx * rx * y1 * y1 - ry * ry * x1 * x1;
  final den = rx * rx * y1 * y1 + ry * ry * x1 * x1;
  var k = den == 0 ? 0.0 : math.sqrt(math.max(0, top / den));
  if (large == sweep) k = -k;
  final cx1 = k * rx * y1 / ry;
  final cy1 = -k * ry * x1 / rx;
  final cx = cosP * cx1 - sinP * cy1 + (from.$1 + to.$1) / 2;
  final cy = sinP * cx1 + cosP * cy1 + (from.$2 + to.$2) / 2;
  double angle(double ux, double uy, double vx, double vy) =>
      math.atan2(ux * vy - uy * vx, ux * vx + uy * vy);

  final t1 = angle(1, 0, (x1 - cx1) / rx, (y1 - cy1) / ry);
  var dt = angle(
    (x1 - cx1) / rx,
    (y1 - cy1) / ry,
    (-x1 - cx1) / rx,
    (-y1 - cy1) / ry,
  );
  if (!sweep && dt > 0) dt -= 2 * math.pi;
  if (sweep && dt < 0) dt += 2 * math.pi;

  final parts = (dt.abs() / (math.pi / 2)).ceil();
  final step = dt / parts;
  final alpha = 4 / 3 * math.tan(step / 4);
  _Pt at(double t) => (
    cx + rx * math.cos(t) * cosP - ry * math.sin(t) * sinP,
    cy + rx * math.cos(t) * sinP + ry * math.sin(t) * cosP,
  );
  _Pt deriv(double t) => (
    -rx * math.sin(t) * cosP - ry * math.cos(t) * sinP,
    -rx * math.sin(t) * sinP + ry * math.cos(t) * cosP,
  );
  final out = <_Seg>[];
  for (var j = 0; j < parts; j++) {
    final a = t1 + j * step;
    final b = a + step;
    final p0 = at(a);
    final p3 = j == parts - 1 ? to : at(b);
    final d0 = deriv(a);
    final d3 = deriv(b);
    out.add(
      _Cubic(
        (p0.$1 + alpha * d0.$1, p0.$2 + alpha * d0.$2),
        (p3.$1 - alpha * d3.$1, p3.$2 - alpha * d3.$2),
        p3,
      ),
    );
  }
  return out;
}
