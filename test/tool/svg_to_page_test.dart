import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_kids_doodle/core/coloring/svg_path_parser.dart';
import 'package:smart_kids_doodle/core/domain/content_models.dart';

import '../../tool/svg_to_page.dart';

/// `tool/svg_to_page.dart` turns a region SVG into page JSON the app can
/// read (FR-TRC-11, ADR-068): every command the artist's program may write
/// becomes absolute M L C Q Z, fills become the palette, and the content
/// validator's page rules are applied.
void main() {
  final fixture = File('test/tool/fixtures/simple_page.svg').readAsStringSync();
  const s = 1024 / 200; // the fixture's viewBox is 200 wide

  Offset at(double x, double y) => Offset(x * s, y * s);

  test('converts the fixture into a valid page', () {
    final r = svgToPage(fixture, id: 'page_test', theme: 'shapes');
    expect(r.errors, isEmpty);
    final json = r.page!;
    expect(json['id'], 'page_test');
    expect(json['theme'], 'shapes');
    expect(json['width'], 1024);
    expect(json['height'], 1024);

    final page = ColoringPage.fromJson(json);
    expect(
      [for (final x in page.regions) x.id],
      ['r1', 'r2', 'r3', 'r4', 'r5', 'r6'],
    );
    expect(
      [for (final x in page.regions) x.label],
      ['sky', 'letter', 'ball', 'leaf', 'sun', 'roof'],
    );
    expect(page.palette, [
      '#99CCFF',
      '#E53935',
      '#43A047',
      '#FDD835',
      '#8E24AA',
    ]);
    expect([for (final x in page.regions) x.targetColor], [0, 1, 2, 2, 3, 4]);

    // Only the commands the app's parser reads, and it reads them all.
    final allowed = RegExp(r'^[MLCQZ0-9.\- ]+$');
    for (final d in [page.outlinePath, ...page.regions.map((x) => x.path)]) {
      expect(allowed.hasMatch(d), isTrue, reason: d);
      expect(() => parseSvgPath(d), returnsNormally);
    }
  });

  test('shapes land where the SVG drew them', () {
    final page = ColoringPage.fromJson(svgToPage(fixture, id: 'p').page!);
    Path region(String label) =>
        parseSvgPath(page.regions.firstWhere((r) => r.label == label).path);

    final letter = region('letter');
    expect(letter.contains(at(70, 40)), isTrue);
    expect(letter.contains(at(100, 80)), isFalse, reason: 'the hole');
    expect(region('ball').contains(at(170, 170)), isTrue);
    expect(region('ball').contains(at(140, 140)), isFalse);
    // Arcs: a circle of radius 20 round (170, 30).
    final sun = region('sun');
    expect(sun.contains(at(170, 30)), isTrue);
    expect(sun.contains(at(170, 12)), isTrue);
    expect(sun.contains(at(150, 12)), isFalse);
    final b = sun.getBounds();
    expect(b.left, closeTo(150 * s, 1));
    expect(b.right, closeTo(190 * s, 1));
    // Relative q / t / c / s commands.
    expect(region('leaf').contains(at(30, 180)), isTrue);
    expect(region('roof').contains(at(50, 50)), isTrue);
    expect(region('sky').getBounds(), const Rect.fromLTWH(0, 0, 1024, 768));
  });

  test('the outline is every region unless the SVG has one', () {
    final page = svgToPage(fixture, id: 'p').page!;
    expect(
      page['outlinePath'],
      [for (final r in page['regions'] as List) (r as Map)['path']].join(' '),
    );
    final withOutline = fixture.replaceFirst(
      '</g>',
      '<path id="outline" d="M10 10 L190 10 L190 190 Z"/></g>',
    );
    final p = svgToPage(withOutline, id: 'p').page!;
    expect(p['outlinePath'], 'M51.2 51.2 L972.8 51.2 L972.8 972.8 Z');
    expect((p['regions'] as List).length, 6);
  });

  test('scales a viewBox to --size and keeps its aspect', () {
    final p = svgToPage(
      '<svg viewBox="100 50 400 200"><rect id="a" x="100" y="50" width="400" height="200" fill="#000000"/></svg>',
      id: 'p',
      size: 800,
    ).page!;
    expect(p['width'], 800);
    expect(p['height'], 400);
    expect(
      (p['regions'] as List).single['path'],
      'M0 0 L800 0 L800 400 L0 400 Z',
    );
  });

  group('rejects', () {
    List<String> errorsOf(String body) =>
        svgToPage('<svg viewBox="0 0 1024 1024">$body</svg>', id: 'p').errors;

    test('transforms', () {
      expect(
        errorsOf(
          '<g transform="scale(2)"><rect id="a" x="0" y="0" width="99" height="99"/></g>',
        ),
        contains(contains('transform')),
      );
    });

    test('a shape without an id', () {
      expect(
        errorsOf('<rect x="0" y="0" width="99" height="99" fill="#000000"/>'),
        contains(contains('no id')),
      );
    });

    test('text and images', () {
      expect(errorsOf('<text id="t">A</text>'), contains(contains('<text')));
    });

    test('a region smaller than a fingertip (validator rule)', () {
      expect(
        errorsOf(
          '<rect id="a" x="0" y="0" width="20" height="20" fill="#000000"/>',
        ),
        contains(contains('smaller than 44x44')),
      );
    });

    test('a hole joined to the outside by a seam (validator rule)', () {
      expect(
        errorsOf(
          '<path id="o" fill="#000000" d="M100 100 L500 100 L500 500 L100 500 '
          'L100 300 L200 300 L200 400 L400 400 L400 200 L200 200 L200 300 '
          'L100 300 Z"/>',
        ),
        contains(contains('seam')),
      );
    });

    test('bad path data', () {
      expect(
        errorsOf('<path id="a" d="M0 0 X 4 4" fill="#000000"/>'),
        contains(contains('unexpected')),
      );
    });

    test('no palette colour at all (validator rule)', () {
      expect(
        errorsOf('<rect id="a" x="0" y="0" width="99" height="99"/>'),
        contains(contains('empty palette')),
      );
    });
  });
}
