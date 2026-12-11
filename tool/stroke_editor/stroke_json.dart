// Stroke-set JSON in the exact shipped format (docs/CONTENT_SPEC.md →
// Stroke set; FR-TRC-11, ADR-068): one compact line, keys in the order
// id, width, height, baseline, strokes; each stroke order, points, then
// `"isDot":true` only for a dot; numbers rounded to 3 decimals and written
// without trailing zeros; a newline at the end. This is what the
// generators write with `jsonEncode`, but spelled out so the output is the
// same on the web (where `jsonEncode(1.0)` gives `1`) as on the VM.
import 'dart:convert';

import 'package:smart_kids_doodle/core/domain/content_models.dart';

/// Parses a stroke-set file with the app's own model.
StrokeSet parseStrokeSet(String json) =>
    StrokeSet.fromJson(jsonDecode(json) as Map<String, dynamic>);

/// [set] as the shipped files spell it, newline included.
String encodeStrokeSet(StrokeSet set) {
  final b = StringBuffer()
    ..write('{"id":${jsonEncode(set.id)}')
    ..write(',"width":${formatNumber(set.width)}')
    ..write(',"height":${formatNumber(set.height)}');
  if (set.baseline != null) {
    b.write(',"baseline":${formatNumber(set.baseline!)}');
  }
  b.write(',"strokes":[');
  for (final (i, s) in set.strokes.indexed) {
    if (i > 0) b.write(',');
    b
      ..write('{"order":${s.order},"points":[')
      ..write(
        s.points
            .map((p) => '[${formatNumber(p.dx)},${formatNumber(p.dy)}]')
            .join(','),
      )
      ..write(']');
    if (s.isDot) b.write(',"isDot":true');
    b.write('}');
  }
  b.write(']}\n');
  return b.toString();
}

/// [v] rounded to 3 decimals, shortest form: `0.5`, `0.451`, `1000`, `0`.
String formatNumber(double v) {
  final n = (v * 1000).round();
  final sign = n < 0 ? '-' : '';
  final a = n.abs();
  final whole = a ~/ 1000;
  final frac = (a % 1000)
      .toString()
      .padLeft(3, '0')
      .replaceFirst(RegExp(r'0+$'), '');
  return frac.isEmpty ? '$sign$whole' : '$sign$whole.$frac';
}
