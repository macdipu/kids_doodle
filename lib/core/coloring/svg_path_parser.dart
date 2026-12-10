import 'dart:ui';

final _token = RegExp(r'[MLCQZ]|-?\d+(?:\.\d+)?');

/// Parses the absolute `M L C Q Z` path data used by coloring pages
/// (docs/CONTENT_SPEC.md). Numbers after M/L repeat as implicit lineTo.
/// Throws [FormatException] on anything else.
Path parseSvgPath(String d) {
  final leftover = d.replaceAll(_token, '').replaceAll(RegExp(r'[\s,]'), '');
  if (leftover.isNotEmpty) {
    throw FormatException('Unsupported path data: "$leftover"', d);
  }
  final tokens = _token.allMatches(d).map((m) => m[0]!).toList();
  final path = Path();
  var i = 0;
  String? cmd;
  var open = false;

  double num_() {
    if (i >= tokens.length) throw FormatException('Missing number', d);
    final t = tokens[i++];
    final v = double.tryParse(t);
    if (v == null) throw FormatException('Expected a number, got "$t"', d);
    return v;
  }

  bool nextIsNumber() =>
      i < tokens.length && double.tryParse(tokens[i]) != null;

  while (i < tokens.length) {
    final t = tokens[i];
    if (double.tryParse(t) == null) {
      cmd = t;
      i++;
    } else if (cmd == null || cmd == 'Z') {
      throw FormatException('Numbers without a command', d);
    }
    switch (cmd) {
      case 'M':
        path.moveTo(num_(), num_());
        open = true;
        cmd = 'L'; // implicit lineTo after moveTo
      case 'L':
        if (!open) throw FormatException('L before M', d);
        path.lineTo(num_(), num_());
      case 'C':
        if (!open) throw FormatException('C before M', d);
        path.cubicTo(num_(), num_(), num_(), num_(), num_(), num_());
      case 'Q':
        if (!open) throw FormatException('Q before M', d);
        path.quadraticBezierTo(num_(), num_(), num_(), num_());
      case 'Z':
        path.close();
        open = false;
      default:
        throw FormatException('Unknown command "$cmd"', d);
    }
    // Consume any repeated coordinate groups for the same command.
    while (cmd != 'Z' && nextIsNumber()) {
      switch (cmd) {
        case 'L':
          path.lineTo(num_(), num_());
        case 'C':
          path.cubicTo(num_(), num_(), num_(), num_(), num_(), num_());
        case 'Q':
          path.quadraticBezierTo(num_(), num_(), num_(), num_());
        default:
          throw FormatException('Unexpected number after $cmd', d);
      }
    }
  }
  return path;
}
