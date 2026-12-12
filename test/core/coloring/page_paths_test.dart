import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_kids_doodle/core/coloring/svg_path_parser.dart';

import '../../../tool/validate_content.dart' show keyholeSeam;

/// Every shipped coloring page JSON.
List<File> pageFiles() =>
    Directory('assets/packs')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.replaceAll(r'\', '/').contains('/pages/'))
        .where((f) => f.path.endsWith('.json'))
        .toList()
      ..sort((a, b) => a.path.compareTo(b.path));

Map<String, dynamic> readPage(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

void main() {
  test('no coloring page joins a hole to the outside with a seam', () {
    final problems = <String>[];
    for (final f in pageFiles()) {
      final page = readPage(f.path);
      final paths = {
        'outline': page['outlinePath'] as String,
        for (final r in page['regions'] as List)
          (r as Map)['id'] as String: r['path'] as String,
      };
      for (final MapEntry(key: name, value: d) in paths.entries) {
        final s = keyholeSeam(d);
        if (s != null) problems.add('${page['id']} $name: $s');
      }
    }
    expect(problems, isEmpty);
  });

  test('the seam check finds a keyhole but not a hole of its own', () {
    // A square with a square hole, joined by a seam at the top left.
    const keyhole =
        'M0 0 L300 0 L300 300 L0 300 L0 0 L100 100 L100 200 L200 200 '
        'L200 100 L100 100 Z';
    const separate =
        'M0 0 L300 0 L300 300 L0 300 Z M100 100 L100 200 L200 200 L200 100 Z';
    // A thin band whose two edges run 6 px apart (a brow).
    const band = 'M0 0 L200 0 L200 6 L0 6 Z';
    expect(keyholeSeam(keyhole), isNotNull);
    expect(keyholeSeam(separate), isNull);
    expect(keyholeSeam(band), isNull);
  });

  test('Q and R: the hole is empty and the bowl below it is solid', () {
    Path outline(String letter) => parseSvgPath(
      readPage(
            'assets/packs/script_latin/pages/page_latin_$letter.json',
          )['outlinePath']
          as String,
    );

    final q = outline('Q');
    expect(q.contains(const Offset(512, 490)), isFalse, reason: 'Q hole');
    // Where the seam ran, from the hole down through the bowl.
    for (var y = 735.0; y < 845; y += 10) {
      expect(q.contains(Offset(515, y)), isTrue, reason: 'Q at y $y');
    }

    final r = outline('R');
    expect(r.contains(const Offset(480, 345)), isFalse, reason: 'R hole');
    for (var y = 450.0; y < 556; y += 10) {
      expect(r.contains(Offset(415, y)), isTrue, reason: 'R at y $y');
    }
    // Between the stem and the leg, under the bowl, stays empty.
    expect(r.contains(const Offset(415, 700)), isFalse);
  });

  test(
    'A has two legs, a crossbar and a triangular hole (UX audit Major 8)',
    () {
      final page = readPage(
        'assets/packs/script_latin/pages/page_latin_A.json',
      );
      final a = parseSvgPath(page['outlinePath'] as String);
      // The legs, the bar between them, and the hole above the bar.
      expect(a.contains(const Offset(370, 800)), isTrue, reason: 'left leg');
      expect(a.contains(const Offset(654, 800)), isTrue, reason: 'right leg');
      expect(a.contains(const Offset(512, 625)), isTrue, reason: 'crossbar');
      expect(a.contains(const Offset(512, 500)), isFalse, reason: 'hole');
      // Between the legs, under the bar, stays empty.
      expect(a.contains(const Offset(512, 780)), isFalse, reason: 'notch');
      // The hole is part of the letter's own region, not a separate one.
      final regions = (page['regions'] as List).cast<Map<String, dynamic>>();
      expect(regions.where((r) => r['label'] == 'letter'), hasLength(1));
      expect(
        regions.length,
        greaterThan(1),
        reason: 'one fill must not finish',
      );
    },
  );

  test('letter and number pages have no ground bar (UX audit Major 8)', () {
    final problems = <String>[];
    for (final f in pageFiles()) {
      final path = f.path.replaceAll(r'\', '/');
      if (!path.contains('/page_latin_')) continue;
      for (final r in readPage(f.path)['regions'] as List) {
        if ((r as Map)['label'] == 'ground') problems.add(path);
      }
    }
    expect(problems, isEmpty);
  });
}
