// Content validator (docs/CONTENT_SPEC.md). Pure Dart; fails CI on any error.
// Usage: dart run tool/validate_content.dart [packsDir]
import 'dart:convert';
import 'dart:io';

final errors = <String>[];
final warnings = <String>[];

/// Picture and word card categories (FR-CNT); keep in step with `groupNames`.
const knownCategories = {
  'animals',
  'birds',
  'fruits',
  'vegetables',
  'vehicles',
  'things',
  'words',
};

/// Card ids used as game faces (picture memory), with the file naming them;
/// checked once every pack's cards are known.
final cardFaces = <(String, String)>[];

/// Word cards' letters (file, letter card id), and the cards that have a
/// stroke set; checked once every pack is read.
final wordLetters = <(String, String)>[];
final tracedCards = <String>{};

/// Every coloring page id in every pack, and the picture words with the
/// page they name as their Meet picture (file, word, page id or null);
/// checked once every pack is read, since a letter may borrow a picture
/// card's page from another pack (ADR-056).
final allPageIds = <String>{};
final wordPictures = <(String, String, String?)>[];

String? sid0(Map<String, dynamic> card) =>
    card['strokeSetId'] == null ? null : card['id'] as String;

/// The asset folders `pubspec.yaml` declares (`assets/packs/nature/`), read
/// once; null when the validator runs away from the project root.
final Set<String>? declaredAssetDirs = () {
  final pubspec = File('pubspec.yaml');
  if (!pubspec.existsSync()) return null;
  final line = RegExp(r'^\s*-\s*(assets/\S*/)\s*$');
  return {
    for (final l in pubspec.readAsLinesSync())
      if (line.firstMatch(l) case final m?) m.group(1)!,
  };
}();

/// A recorded clip that ships (ADR-063) must sit in a folder pubspec.yaml
/// declares, else Flutter leaves it out of the app and the child hears
/// text-to-speech instead: [path] is relative to [pack].
void checkClipDeclared(File card, Directory pack, Object? path) {
  final declared = declaredAssetDirs;
  final full = '${pack.path}/$path'.replaceAll(r'\', '/');
  if (declared == null || !full.startsWith('assets/')) return;
  final dir = full.substring(0, full.lastIndexOf('/') + 1);
  if (!declared.contains(dir))
    err('${card.path}: clip $path ships but pubspec.yaml lacks "- $dir"');
}

void err(String m) => errors.add(m);
void warn(String m) => warnings.add(m);

Map<String, dynamic>? readJson(File f) {
  try {
    final v = jsonDecode(f.readAsStringSync());
    if (v is Map<String, dynamic>) return v;
    err('${f.path}: root must be an object');
  } on Object catch (e) {
    err('${f.path}: invalid JSON ($e)');
  }
  return null;
}

List<File> jsonFiles(Directory d) => d.existsSync()
    ? (d
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.json'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path)))
    : [];

/// Parses absolute M/L/C/Q/Z path data. Returns null on unsupported syntax.
({double minX, double minY, double maxX, double maxY, bool closed})? pathInfo(
  String d,
) {
  final tokens = RegExp(r'[MLCQZ]|-?\d+(?:\.\d+)?')
      .allMatches(d)
      .map((m) => m[0]!)
      .toList();
  final stripped = d.replaceAll(RegExp(r'[MLCQZ\s,]|-?\d+(?:\.\d+)?'), '');
  if (stripped.isNotEmpty || tokens.isEmpty || tokens.first != 'M') return null;
  final xs = <double>[];
  final ys = <double>[];
  final nums = <double>[];
  void flush() {
    if (nums.length.isOdd) nums.removeLast();
    for (var i = 0; i < nums.length; i += 2) {
      xs.add(nums[i]);
      ys.add(nums[i + 1]);
    }
    nums.clear();
  }

  for (final t in tokens) {
    if (RegExp('[MLCQZ]').hasMatch(t)) {
      flush();
    } else {
      nums.add(double.parse(t));
    }
  }
  flush();
  if (xs.isEmpty) return null;
  return (
    minX: xs.reduce((a, b) => a < b ? a : b),
    minY: ys.reduce((a, b) => a < b ? a : b),
    maxX: xs.reduce((a, b) => a > b ? a : b),
    maxY: ys.reduce((a, b) => a > b ? a : b),
    closed: tokens.last == 'Z',
  );
}

/// The end points of each subpath of absolute `M L C Q Z` data (curve
/// control points skipped). Assumes [pathInfo] accepted [d].
List<List<(double, double)>> subpathPoints(String d) {
  final tokens = RegExp(r'[MLCQZ]|-?\d+(?:\.\d+)?')
      .allMatches(d)
      .map((m) => m[0]!)
      .toList();
  final out = <List<(double, double)>>[];
  var cmd = '';
  var i = 0;
  double n() => double.parse(tokens[i++]);
  while (i < tokens.length) {
    if (double.tryParse(tokens[i]) == null) cmd = tokens[i++];
    if (i >= tokens.length && cmd != 'Z') break;
    switch (cmd) {
      case 'M':
        out.add([(n(), n())]);
        cmd = 'L';
      case 'L' when out.isNotEmpty:
        out.last.add((n(), n()));
      case 'Q' when out.isNotEmpty:
        i += 2;
        out.last.add((n(), n()));
      case 'C' when out.isNotEmpty:
        i += 4;
        out.last.add((n(), n()));
      default:
        if (cmd != 'Z') return out;
    }
  }
  return out;
}

double _polyArea(List<(double, double)> poly) {
  var a = 0.0;
  for (var i = 0; i < poly.length; i++) {
    final (x1, y1) = poly[i];
    final (x2, y2) = poly[(i + 1) % poly.length];
    a += x1 * y2 - x2 * y1;
  }
  return (a / 2).abs();
}

/// A hole joined to the outside by a hairline seam ("keyhole"): one ring
/// passes twice within [gap] px of the same spot, splitting itself into two
/// loops that each enclose at least [loop] px². The seam shows as a thin
/// unfilled slit; a hole must be its own subpath instead (as on O and P).
/// A tight curve or a thin band (a brow) has close vertices too, but one
/// side of them encloses next to nothing. Returns a description, or null.
String? keyholeSeam(String d, {double gap = 8, double loop = 2000}) {
  for (final ring in subpathPoints(d)) {
    final pts = [
      for (final (i, p) in ring.indexed)
        if (i == 0 || p != ring[i - 1]) p,
    ];
    if (pts.length > 1 && pts.first == pts.last) pts.removeLast();
    for (var a = 0; a < pts.length; a++) {
      for (var b = a + 1; b < pts.length; b++) {
        final dx = pts[a].$1 - pts[b].$1;
        final dy = pts[a].$2 - pts[b].$2;
        if (dx * dx + dy * dy >= gap * gap) continue;
        final one = _polyArea(pts.sublist(a, b + 1));
        final other = _polyArea([...pts.sublist(b), ...pts.sublist(0, a + 1)]);
        if (one >= loop && other >= loop) {
          return 'ring passes ${pts[a]} and ${pts[b]} twice';
        }
      }
    }
  }
  return null;
}

void checkPath(
  String where,
  String d, {
  required bool isRegion,
  double w = 1024,
  double h = 1024,
}) {
  final info = pathInfo(d);
  if (info == null) {
    err('$where: unsupported or empty path (use absolute M L C Q Z only)');
    return;
  }
  if (!info.closed) err('$where: path must end with Z (closed)');
  final seam = keyholeSeam(d);
  if (seam != null) {
    err(
      '$where: hole joined to the outside by a seam ($seam); '
      'draw the hole as its own subpath',
    );
  }
  if (info.minX < 0 || info.minY < 0 || info.maxX > w || info.maxY > h) {
    err('$where: path outside 0..${w.toInt()} canvas');
  }
  if (isRegion &&
      ((info.maxX - info.minX) < 44 || (info.maxY - info.minY) < 44)) {
    err('$where: region smaller than 44x44 px');
  }
}

void validateStrokes(File f, Map<String, dynamic> j) {
  final id = j['id'];
  if (f.uri.pathSegments.last != '$id.json')
    err('${f.path}: id "$id" must match file name');
  final strokes = (j['strokes'] as List?) ?? [];
  if (strokes.isEmpty) err('${f.path}: no strokes');
  for (var i = 0; i < strokes.length; i++) {
    final s = strokes[i] as Map<String, dynamic>;
    if (s['order'] != i + 1)
      err('${f.path}: stroke orders must be contiguous from 1');
    final pts = (s['points'] as List?) ?? [];
    final dot = s['isDot'] == true;
    if (pts.length < (dot ? 1 : 2))
      err('${f.path}: stroke ${i + 1} has too few points');
    if (!dot && pts.length > 40)
      warn('${f.path}: stroke ${i + 1} has >40 points');
    for (final p in pts) {
      final l = p as List;
      if (l.length != 2 || l.any((n) => n is! num || n < 0 || n > 1)) {
        err('${f.path}: stroke ${i + 1} point $p outside 0..1');
        break;
      }
    }
  }
}

void validatePage(File f, Map<String, dynamic> j) {
  final id = j['id'];
  if (f.uri.pathSegments.last != '$id.json')
    err('${f.path}: id "$id" must match file name');
  final w = (j['width'] as num).toDouble();
  final h = (j['height'] as num).toDouble();
  checkPath(
    '${f.path} outline',
    j['outlinePath'] as String,
    isRegion: false,
    w: w,
    h: h,
  );
  final palette = (j['palette'] as List).cast<String>();
  if (palette.isEmpty) err('${f.path}: empty palette');
  for (final c in palette) {
    if (!RegExp(r'^#[0-9A-Fa-f]{6}$').hasMatch(c))
      err('${f.path}: bad color $c');
  }
  final regions = (j['regions'] as List).cast<Map<String, dynamic>>();
  if (regions.isEmpty) err('${f.path}: no regions');
  final ids = <String>{};
  for (final r in regions) {
    if (!ids.add(r['id'] as String))
      err('${f.path}: duplicate region id ${r['id']}');
    checkPath(
      '${f.path} ${r['id']}',
      r['path'] as String,
      isRegion: true,
      w: w,
      h: h,
    );
    final tc = r['targetColor'];
    if (tc != null && (tc is! int || tc < 0 || tc >= palette.length)) {
      err('${f.path} ${r['id']}: targetColor $tc not in palette');
    }
  }
}

void validateGame(File f, Map<String, dynamic> j) {
  final id = j['id'];
  if (f.uri.pathSegments.last != '$id.json')
    err('${f.path}: id "$id" must match file name');
  final levels = (j['levels'] as List?) ?? [];
  if (levels.isEmpty) err('${f.path}: no levels');
  // Three levels, plus letter to picture's lowercase level (FR-DRG-02).
  final lowercaseLast =
      levels.isNotEmpty && (levels.last as Map)['lowercase'] == true;
  // ... and the shape games' colour level (ADR-061).
  final shapeGame = id == 'shape_sorter' || id == 'shadow_match';
  final colourLast =
      shapeGame && levels.isNotEmpty && (levels.last as Map)['colors'] != null;
  if (levels.length > (lowercaseLast || colourLast ? 4 : 3))
    warn('${f.path}: more than 3 levels');
  final rounds = j['roundsPerSession'];
  if (rounds != null && (rounds is! int || rounds < 1))
    err('${f.path}: roundsPerSession must be a positive integer');
  // How the demo hand shows the game (ADR-070).
  final demo = j['demo'];
  if (demo != null && !const {'answer', 'neutral', 'none'}.contains(demo))
    err('${f.path}: demo must be answer, neutral or none');
  // Shapes `shapePath` draws (lib/core/shapes/shape_paths.dart).
  const known = {
    'circle', 'square', 'triangle', 'star', 'heart', 'diamond', //
    'oval', 'rectangle', 'pentagon', 'hexagon',
  };
  if (shapeGame) {
    for (final (i, l) in levels.indexed) {
      final shapes = ((l as Map)['shapes'] as List?)?.cast<String>() ?? [];
      if (shapes.length < 2) err('${f.path}: a level needs at least 2 shapes');
      if (shapes.toSet().length != shapes.length)
        err('${f.path}: duplicate shape in a level');
      for (final s in shapes) {
        if (!known.contains(s)) err('${f.path}: unknown shape "$s"');
      }
      final colors = l['colors'];
      if (colors == null) continue;
      // A colour level: every shape in every colour, at most 9 pieces.
      if (i != levels.length - 1)
        err('${f.path}: only the last level may set colors');
      if (colors is! List || colors.length < 2) {
        err('${f.path}: colors needs at least 2 colours');
        continue;
      }
      final names = <String>{};
      final rgbs = <String>{};
      for (final c in colors) {
        final name = c is Map ? c['name'] : null;
        final rgb = c is Map ? c['rgb'] : null;
        if (name is! String || name.isEmpty || !names.add(name))
          err('${f.path}: each colour needs a unique name');
        if (rgb is! String ||
            !RegExp(r'^#[0-9A-Fa-f]{6}$').hasMatch(rgb) ||
            !rgbs.add(rgb.toUpperCase()))
          err('${f.path}: each colour needs a unique #RRGGBB rgb');
      }
      if (shapes.length * colors.length > 9)
        err('${f.path}: a colour level has at most 9 pieces');
    }
  }
  if (id == 'memory_cards') {
    for (final l in levels) {
      final level = l as Map;
      final pairs = level['pairs'];
      // 6 pairs is 12 cards: still at least 72 dp each on a small phone.
      if (pairs is! int || pairs < 2 || pairs > 6)
        err('${f.path}: pairs must be 2 to 6');
      final faces = (level['faces'] as List?)?.cast<String>() ?? [];
      if (faces.toSet().length != faces.length)
        err('${f.path}: duplicate face in a level');
      if (pairs is int && faces.length < pairs)
        err('${f.path}: a level needs at least as many faces as pairs');
      for (final s in faces) {
        // A face is a shape, or a letter or numeral of one or two characters.
        if (!known.contains(s) && (s.isEmpty || s.runes.length > 2))
          err('${f.path}: unknown face "$s"');
      }
    }
  }
  if (id == 'color_memory') {
    // Faces are colour card ids, checked once every pack's cards are read.
    for (final l in levels) {
      final level = l as Map;
      final pairs = level['pairs'];
      if (pairs is! int || pairs < 2 || pairs > 6)
        err('${f.path}: pairs must be 2 to 6');
      final faces = (level['faces'] as List?)?.cast<String>() ?? [];
      if (faces.toSet().length != faces.length)
        err('${f.path}: duplicate face in a level');
      if (pairs is int && faces.length < pairs)
        err('${f.path}: a level needs at least as many faces as pairs');
      for (final face in faces) {
        cardFaces.add((f.path, face));
      }
    }
  }
  if (id == 'picture_memory') {
    // Faces come per card group (`byGroup.<group>.faces`): picture card ids,
    // checked against every pack's cards once all are read.
    var maxPairs = 0;
    for (final l in levels) {
      final pairs = (l as Map)['pairs'];
      if (pairs is! int || pairs < 2 || pairs > 6) {
        err('${f.path}: pairs must be 2 to 6');
      } else if (pairs > maxPairs) {
        maxPairs = pairs;
      }
    }
    final byGroup = j['byGroup'];
    if (byGroup is! Map || byGroup.isEmpty) {
      err('${f.path}: needs "byGroup" with faces per card group');
    } else {
      byGroup.forEach((group, v) {
        final faces = ((v as Map)['faces'] as List?)?.cast<String>() ?? [];
        if (faces.toSet().length != faces.length)
          err('${f.path}: duplicate face in $group');
        if (faces.length < maxPairs)
          err('${f.path}: $group needs at least $maxPairs faces');
        for (final face in faces) {
          cardFaces.add((f.path, face));
        }
      });
    }
  }
  if (id == 'word_picture' || id == 'letter_picture') {
    // Pairs of a word card and its picture card, checked against every
    // pack's cards once all are read; each level shows 2–4 pictures.
    final pairs = (j['pairs'] as List?)?.cast<Map<String, dynamic>>() ?? [];
    for (final l in levels) {
      final choices = (l as Map)['choices'];
      if (choices is! int || choices < 2 || choices > 4) {
        err('${f.path}: choices must be 2 to 4');
      } else if (pairs.length < choices) {
        err('${f.path}: needs at least $choices pairs');
      }
    }
    for (final p in pairs) {
      for (final key in ['word', 'picture']) {
        final v = p[key];
        if (v is! String) {
          err('${f.path}: each pair needs a "$key" card id');
        } else {
          cardFaces.add((f.path, v));
        }
      }
    }
  }
  if (id == 'missing_letter' || id == 'missing_number') {
    // Cards in order (checked once all packs are read); a level's run must
    // fit in the sequence and leave enough letters for the choices.
    // One `sequence`, or named `sequences` (A–Z, a–z); each is checked.
    final sequences = [
      if (j['sequences'] case final Map<String, dynamic> named)
        for (final s in named.values) (s as List?) ?? const []
      else
        (j['sequence'] as List?) ?? const [],
    ];
    for (final sequence in sequences) {
      for (final s in sequence) {
        if (s is String) {
          cardFaces.add((f.path, s));
        } else {
          err('${f.path}: sequence lists card ids');
        }
      }
      if (sequence.toSet().length != sequence.length) {
        err('${f.path}: a card appears twice in the sequence');
      }
      for (final l in levels) {
        final level = l as Map;
        final shown = level['shown'];
        final choices = level['choices'];
        if (shown is! int || shown < 2 || shown > sequence.length) {
          err('${f.path}: "shown" must be 2 to ${sequence.length}');
        } else if (choices is! int ||
            choices < 2 ||
            choices - 1 > sequence.length - shown) {
          err(
            '${f.path}: "choices" must be 2 to '
            '${sequence.length - shown + 1}',
          );
        }
      }
    }
  }
  if (id == 'letter_picture') {
    // A lowercase card may play its capital's pairs.
    final alias = (j['alias'] as Map?) ?? const {};
    final words = {
      for (final p in (j['pairs'] as List?) ?? const []) (p as Map)['word'],
    };
    for (final e in alias.entries) {
      cardFaces.add((f.path, e.key as String));
      if (!words.contains(e.value)) {
        err('${f.path}: alias ${e.key} names ${e.value}, which has no pairs');
      }
    }
    // The lowercase level shows a capital's small letter, found by reading
    // the alias map backwards, so each capital has at most one small card.
    if (alias.values.toSet().length != alias.length) {
      err('${f.path}: two alias entries name the same capital');
    }
    for (var i = 0; i < levels.length; i++) {
      final lowercase = (levels[i] as Map)['lowercase'];
      if (lowercase == null) continue;
      if (lowercase is! bool) {
        err('${f.path}: "lowercase" must be true or false');
      } else if (lowercase && i != levels.length - 1) {
        err('${f.path}: only the last level can be lowercase');
      } else if (lowercase && alias.isEmpty) {
        err('${f.path}: a lowercase level needs an "alias" map');
      }
    }
  }
  if (id == 'feed_monster') {
    // Pools of cards (checked once all packs are read), each with the
    // character its cookie shows; every level needs right and wrong
    // cookies.
    final pools = (j['pools'] as Map?) ?? const {};
    final labels = (j['labels'] as Map?) ?? const {};
    if (pools.isEmpty) err('${f.path}: needs "pools"');
    for (final e in pools.entries) {
      final cards = (e.value as List?) ?? const [];
      if (cards.length < 2) err('${f.path}: pool ${e.key} needs 2 cards');
      for (final c in cards) {
        if (c is! String) {
          err('${f.path}: pool ${e.key} lists card ids');
          continue;
        }
        cardFaces.add((f.path, c));
        if (labels[c] is! String) err('${f.path}: no label for $c');
      }
    }
    for (final l in levels) {
      final level = l as Map;
      final foods = level['foods'];
      final right = level['right'];
      if (foods is! int || foods < 2 || foods > 8) {
        err('${f.path}: "foods" must be 2 to 8');
      } else if (right is! int || right < 1 || right >= foods) {
        err('${f.path}: "right" must be 1 to ${foods - 1}');
      }
    }
  }
  if (id == 'dot_to_dot') {
    // Shapes of 4–20 dots on the 0–1 square; each level names shapes that
    // exist.
    final names = <String>{};
    for (final p in (j['pictures'] as List?) ?? const []) {
      final pic = p as Map;
      final name = pic['name'];
      if (name is! String || !names.add(name)) {
        err('${f.path}: each picture needs a unique "name"');
      }
      if (pic['rgb'] is! String ||
          !RegExp(r'^#[0-9A-Fa-f]{6}$').hasMatch(pic['rgb'] as String)) {
        err('${f.path}: picture $name needs "rgb" as #RRGGBB');
      }
      final points = (pic['points'] as List?) ?? const [];
      if (points.length < 4 || points.length > 20) {
        err('${f.path}: picture $name needs 4 to 20 points');
      }
      for (final q in points) {
        final l = q as List;
        if (l.length != 2 || l.any((v) => v is! num || v < 0 || v > 1)) {
          err('${f.path}: picture $name point $q outside 0..1');
          break;
        }
      }
    }
    for (final l in levels) {
      final wanted = ((l as Map)['pictures'] as List?) ?? const [];
      if (wanted.isEmpty) err('${f.path}: a level needs "pictures"');
      for (final w in wanted) {
        if (!names.contains(w)) err('${f.path}: unknown picture $w');
      }
    }
  }
  if (id == 'bubble_count') {
    // Number cards in order (index = value; checked once all packs are
    // read); each level counts 1–10 bubbles with choices that exist.
    final numbers = (j['numbers'] as List?) ?? const [];
    for (final n in numbers) {
      if (n is String) {
        cardFaces.add((f.path, n));
      } else {
        err('${f.path}: numbers lists card ids');
      }
    }
    for (final l in levels) {
      final level = l as Map;
      final lo = level['min'];
      final hi = level['max'];
      final choices = level['choices'];
      if (lo is! int || hi is! int || lo < 1 || hi > 10 || lo > hi) {
        err('${f.path}: "min" and "max" must be 1 to 10, min ≤ max');
      } else if (numbers.length < hi + 3) {
        err('${f.path}: "numbers" must go to at least ${hi + 2}');
      }
      if (choices is! int || choices < 2 || choices > 4) {
        err('${f.path}: "choices" must be 2 to 4');
      }
    }
  }
  if (id == 'balloon_pop') {
    // Pools of cards (checked once all packs are read); every level needs
    // balloons, some carrying the called card, and a rise speed.
    final pools = (j['pools'] as Map?) ?? const {};
    if (pools.isEmpty) err('${f.path}: needs "pools"');
    for (final e in pools.entries) {
      final cards = (e.value as List?) ?? const [];
      if (cards.length < 2) err('${f.path}: pool ${e.key} needs 2 cards');
      for (final c in cards) {
        if (c is String) {
          cardFaces.add((f.path, c));
        } else {
          err('${f.path}: pool ${e.key} lists card ids');
        }
      }
    }
    for (final l in levels) {
      final level = l as Map;
      final balloons = level['balloons'];
      final targets = level['targets'];
      final speed = level['speed'];
      if (balloons is! int || balloons < 2 || balloons > 12) {
        err('${f.path}: "balloons" must be 2 to 12');
      } else if (targets is! int || targets < 1 || targets >= balloons) {
        err('${f.path}: "targets" must be 1 to ${balloons - 1}');
      }
      if (speed is! num || speed <= 0 || speed > 0.5) {
        err('${f.path}: "speed" must be above 0 and at most 0.5');
      }
    }
  }
  if (id == 'odd_one_out') {
    // Groups of pictures (card ids, checked once all packs are read); every
    // level needs a group with enough pictures and another to take from.
    final groups = (j['groups'] as Map?) ?? const {};
    if (groups.length < 2) err('${f.path}: needs at least 2 "groups"');
    for (final e in groups.entries) {
      for (final p in (e.value as List?) ?? const []) {
        if (p is String) {
          cardFaces.add((f.path, p));
        } else {
          err('${f.path}: group ${e.key} lists card ids');
        }
      }
    }
    for (final pair in (j['near'] as List?) ?? const []) {
      for (final g in (pair as List)) {
        if (!groups.containsKey(g)) err('${f.path}: near names group $g');
      }
    }
    for (final l in levels) {
      final choices = (l as Map)['choices'];
      if (choices is! int || choices < 3) {
        err('${f.path}: a level needs "choices" of at least 3');
      } else if (!groups.values.any(
        (g) => ((g as List?)?.length ?? 0) >= choices - 1,
      )) {
        err('${f.path}: no group has ${choices - 1} pictures');
      }
    }
  }
  if (id == 'sound_safari') {
    // Pairs of a letter and a picture whose name starts with it, each in a
    // group (card ids, checked once all packs are read); every level deals
    // 2–4 pictures from its groups, the wrong ones from other letters.
    final pairs = (j['pairs'] as List?)?.cast<Map<String, dynamic>>() ?? [];
    if (pairs.isEmpty) err('${f.path}: needs "pairs"');
    for (final p in pairs) {
      for (final key in ['letter', 'picture']) {
        final v = p[key];
        if (v is! String) {
          err('${f.path}: each pair needs a "$key" card id');
        } else {
          cardFaces.add((f.path, v));
        }
      }
      if (p['group'] is! String) err('${f.path}: each pair needs a "group"');
    }
    for (final l in levels) {
      final level = l as Map;
      final choices = level['choices'];
      final groups = (level['groups'] as List?)?.cast<String>();
      if (groups != null && groups.isEmpty) {
        err('${f.path}: a level\'s "groups" is empty');
      }
      for (final g in groups ?? const <String>[]) {
        if (!pairs.any((p) => p['group'] == g)) {
          err('${f.path}: no pair is in group $g');
        }
      }
      final letters = {
        for (final p in pairs)
          if (groups == null || groups.contains(p['group'])) p['letter'],
      };
      if (choices is! int || choices < 2 || choices > 4) {
        err('${f.path}: choices must be 2 to 4');
      } else if (letters.length < choices) {
        err('${f.path}: a level needs pictures of $choices letters');
      }
    }
    final letters = {for (final p in pairs) p['letter']};
    for (final e in ((j['alias'] as Map?) ?? const {}).entries) {
      cardFaces.add((f.path, e.key as String));
      if (!letters.contains(e.value)) {
        err('${f.path}: alias ${e.key} names ${e.value}, which has no pairs');
      }
    }
  }
  if (id == 'picture_sort') {
    // Colours with their pictures (card ids, checked once all packs are
    // read); each level needs enough colours with enough pictures.
    final rgb = RegExp(r'^#[0-9A-Fa-f]{6}$');
    final colors = (j['colors'] as List?)?.cast<Map<String, dynamic>>() ?? [];
    for (final c in colors) {
      if (c['name'] is! String) err('${f.path}: each color needs a "name"');
      if (c['rgb'] is! String || !rgb.hasMatch(c['rgb'] as String)) {
        err('${f.path}: color ${c['name']} needs "rgb" as #RRGGBB');
      }
      // The colour card this colour belongs to (optional): played from
      // that card, the colour is always in the round.
      switch (c['card']) {
        case null:
          break;
        case final String card:
          cardFaces.add((f.path, card));
        default:
          err('${f.path}: color ${c['name']} "card" must be a card id');
      }
      for (final p in (c['pictures'] as List?) ?? const []) {
        if (p is String) {
          cardFaces.add((f.path, p));
        } else {
          err('${f.path}: pictures are card ids');
        }
      }
    }
    for (final l in levels) {
      final level = l as Map;
      final wanted = level['colors'];
      final per = level['perColor'] ?? 2;
      if (wanted is! int || wanted < 2) {
        err('${f.path}: a level needs "colors" of at least 2');
      } else if (per is! int || per < 1) {
        err('${f.path}: "perColor" must be at least 1');
      } else if (colors
              .where((c) => ((c['pictures'] as List?)?.length ?? 0) >= per)
              .length <
          wanted) {
        err('${f.path}: needs $wanted colors with $per pictures each');
      }
    }
  }
  if (id == 'color_sort') {
    final rgb = RegExp(r'^#[0-9A-Fa-f]{6}$');
    // Colour card id → the colour it brings into a `withCard` level.
    final cardColors = j['cardColors'];
    if (cardColors != null && cardColors is! Map)
      err('${f.path}: "cardColors" maps colour card ids to colours');
    if (cardColors is Map) {
      cardColors.forEach((card, c) {
        cardFaces.add((f.path, card as String));
        if (c is! Map || c['name'] is! String || (c['name'] as String).isEmpty)
          err('${f.path}: cardColors.$card needs a spoken name');
        if (c is! Map ||
            c['rgb'] is! String ||
            !rgb.hasMatch(c['rgb'] as String))
          err('${f.path}: cardColors.$card needs rgb as #RRGGBB');
      });
    }
    for (final l in levels) {
      final level = l as Map;
      final colors =
          (level['colors'] as List?)?.cast<Map<String, dynamic>>() ?? [];
      if (colors.length < 2) err('${f.path}: a level needs at least 2 colors');
      final names = colors.map((c) => c['name']).toList();
      if (names.toSet().length != names.length)
        err('${f.path}: duplicate color name in a level');
      for (final c in colors) {
        if (c['name'] is! String || (c['name'] as String).isEmpty)
          err('${f.path}: a color needs a spoken name');
        if (c['rgb'] is! String || !rgb.hasMatch(c['rgb'] as String))
          err('${f.path}: color "${c['name']}" needs rgb as #RRGGBB');
      }
      final items = (level['items'] as List?)?.cast<String>() ?? [];
      if (items.isEmpty) err('${f.path}: a level needs items');
      for (final s in items) {
        if (!known.contains(s)) err('${f.path}: unknown shape "$s"');
      }
      final per = level['itemsPerColor'];
      if (per != null && (per is! int || per < 1 || per > 3))
        err('${f.path}: itemsPerColor must be 1 to 3');
      final total = colors.length * ((per as int?) ?? 2);
      if (total > 9) err('${f.path}: more than 9 items do not fit a phone');
    }
  }
  if (id == 'size_order') {
    for (final l in levels) {
      final level = l as Map;
      final count = level['count'];
      if (count is! int || count < 2 || count > 5)
        err('${f.path}: count must be 2 to 5');
      final shapes = (level['shapes'] as List?)?.cast<String>() ?? [];
      if (shapes.isEmpty) err('${f.path}: a level needs shapes');
      for (final s in shapes) {
        if (!known.contains(s)) err('${f.path}: unknown shape "$s"');
      }
      final minScale = level['minScale'];
      if (minScale != null &&
          (minScale is! num || minScale < 0.3 || minScale >= 1))
        err('${f.path}: minScale must be at least 0.3 and below 1');
    }
  }
  if (id == 'number_train') {
    for (final l in levels) {
      final level = l as Map;
      final from = level['from'];
      final to = level['to'];
      final cars = level['cars'];
      final missing = level['missing'] ?? cars;
      if (from is! int || to is! int || cars is! int || missing is! int) {
        err('${f.path}: from, to and cars must be integers');
        continue;
      }
      if (from < 0 || to > 20) err('${f.path}: numbers must be 0 to 20');
      if (cars < 2 || cars > 6) err('${f.path}: cars must be 2 to 6');
      if (to - from + 1 < cars)
        err('${f.path}: from..to has fewer numbers than cars');
      if (missing < 1 || missing > cars)
        err('${f.path}: missing must be 1 to cars');
    }
  }
  if (id == 'count_drop') {
    for (final l in levels) {
      final level = l as Map;
      final lo = level['min'];
      final hi = level['max'];
      final spare = level['spare'] ?? 2;
      final gMin = level['givenMin'] ?? 0;
      final gMax = level['givenMax'] ?? 0;
      if (lo is! int ||
          hi is! int ||
          spare is! int ||
          gMin is! int ||
          gMax is! int) {
        err('${f.path}: min, max, spare, givenMin, givenMax must be integers');
        continue;
      }
      if (lo < 1 || hi > 10 || lo > hi)
        err('${f.path}: need 1 <= min <= max <= 10');
      if (gMin < 0 || gMax < gMin)
        err('${f.path}: need 0 <= givenMin <= givenMax');
      if (gMax > 0 && gMin < 1) err('${f.path}: givenMin must be at least 1');
      if (gMin >= hi) err('${f.path}: givenMin must be below max');
      // Items left to drag: the number minus what is given, plus spares.
      final most = hi - gMin + spare;
      if (most > 9) err('${f.path}: up to $most items do not fit a phone');
      final items = (level['items'] as List?)?.cast<String>() ?? [];
      if (items.isEmpty) err('${f.path}: a level needs items');
      for (final s in items) {
        if (!known.contains(s)) err('${f.path}: unknown shape "$s"');
      }
      final take = level['take'];
      if (take == null) continue;
      if (take is! Map) {
        err('${f.path}: take must be an object');
        continue;
      }
      final tLo = take['min'];
      final tHi = take['max'];
      final rMin = take['removeMin'];
      final rMax = take['removeMax'];
      if (tLo is! int || tHi is! int || rMin is! int || rMax is! int) {
        err('${f.path}: take needs integer min, max, removeMin, removeMax');
        continue;
      }
      if (tLo < 1 || tLo > tHi) err('${f.path}: take needs 1 <= min <= max');
      if (rMin < 1 || rMin > rMax)
        err('${f.path}: take needs 1 <= removeMin <= removeMax');
      // Everything starts in the basket.
      if (tHi + rMax > 9)
        err('${f.path}: take starts up to ${tHi + rMax} items; at most 9 fit');
    }
  }
  if (id == 'build_picture') {
    final pictures = (j['pictures'] as Map?)?.cast<String, dynamic>() ?? {};
    final rgb = RegExp(r'^#[0-9A-Fa-f]{6}$');
    pictures.forEach((name, parts) {
      final list = (parts as List?)?.cast<Map<String, dynamic>>() ?? [];
      if (list.length < 2 || list.length > 6)
        err('${f.path}: picture "$name" needs 2 to 6 parts');
      for (final p in list) {
        if (!known.contains(p['shape']))
          err('${f.path}: picture "$name" has unknown shape "${p['shape']}"');
        for (final k in ['x', 'y', 'size']) {
          final v = p[k];
          if (v is! num || v <= 0 || v >= 1)
            err('${f.path}: picture "$name" $k must be between 0 and 1');
        }
        final c = p['rgb'];
        if (c != null && (c is! String || !rgb.hasMatch(c)))
          err('${f.path}: picture "$name" rgb must be #RRGGBB');
      }
    });
    for (final l in levels) {
      final names = ((l as Map)['pictures'] as List?)?.cast<String>() ?? [];
      if (names.isEmpty) err('${f.path}: a level needs pictures');
      for (final n in names) {
        if (!pictures.containsKey(n)) err('${f.path}: unknown picture "$n"');
      }
    }
  }
}

/// Locales with a voice pack, and every strings file's locale; checked
/// once every pack is read (a string locale needs a voice pack, ADR-057).
final voiceLocales = <String>{};
final stringLocales = <(String, String)>[];

/// A pack's `pack.json`: voice packs name their locale and TTS language,
/// script packs their script (FR-LOC-01).
void validatePackInfo(File f, Map<String, dynamic> j) {
  if (j['type'] == 'voice') {
    final locale = j['locale'];
    if (locale is! String || locale.isEmpty) {
      err('${f.path}: a voice pack needs a "locale"');
    } else if (!voiceLocales.add(locale)) {
      err('${f.path}: a second voice pack for locale $locale');
    }
    if (j['ttsLanguage'] is! String)
      err('${f.path}: a voice pack needs a "ttsLanguage"');
    if (j['name'] is! String) err('${f.path}: a voice pack needs a "name"');
  }
  if (j['type'] == 'script' && j['script'] is! String)
    err('${f.path}: a script pack needs a "script"');
}

/// `strings/*.json`: `{"locale": "en", "strings": {key: text}}`.
void validateStrings(File f, Map<String, dynamic> j) {
  final locale = j['locale'];
  if (locale is! String || locale.isEmpty) {
    err('${f.path}: strings need a "locale"');
  } else {
    stringLocales.add((f.path, locale));
  }
  final strings = j['strings'];
  if (strings is! Map) {
    err('${f.path}: "strings" must be an object');
    return;
  }
  for (final MapEntry(:key, :value) in strings.entries) {
    if (value is! String || value.trim().isEmpty)
      err('${f.path}: string "$key" must be non-empty text');
  }
}

void main(List<String> args) {
  final root = Directory(args.isNotEmpty ? args.first : 'assets/packs');
  if (!root.existsSync()) {
    stderr.writeln('No packs dir: ${root.path}');
    exit(1);
  }
  final cardIds = <String>{};
  final missingGames = <String>{};
  for (final pack in root.listSync().whereType<Directory>()) {
    final packFile = File('${pack.path}/pack.json');
    if (!packFile.existsSync()) {
      err('${pack.path}: missing pack.json');
      continue;
    }
    if (readJson(packFile) case final info?) validatePackInfo(packFile, info);
    for (final f in jsonFiles(Directory('${pack.path}/strings'))) {
      final j = readJson(f);
      if (j != null) validateStrings(f, j);
    }

    final strokeIds = <String>{};
    for (final f in jsonFiles(Directory('${pack.path}/strokes'))) {
      final j = readJson(f);
      if (j == null) continue;
      validateStrokes(f, j);
      strokeIds.add(j['id'] as String);
    }
    final gameIds = <String>{};
    for (final f in jsonFiles(Directory('${pack.path}/games'))) {
      final j = readJson(f);
      if (j == null) continue;
      validateGame(f, j);
      gameIds.add(j['id'] as String);
    }
    final pageIds = <String>{};
    for (final f in jsonFiles(Directory('${pack.path}/pages'))) {
      final j = readJson(f);
      if (j == null) continue;
      validatePage(f, j);
      pageIds.add(j['id'] as String);
    }
    allPageIds.addAll(pageIds);
    for (final f in jsonFiles(Directory('${pack.path}/cards'))) {
      final j = readJson(f);
      if (j == null) continue;
      final id = j['id'] as String;
      if (!cardIds.add(id)) err('${f.path}: duplicate card id $id');
      if (f.uri.pathSegments.last != '$id.json')
        err('${f.path}: id must match file name');
      final isPicture = j['type'] == 'picture' || j['type'] == 'word';
      // Shape cards are the same in every script: no script, ids start
      // with `shapes_`, and their coloring page is their face.
      final isShape = j['type'] == 'shape';
      // Colour cards likewise: no script, ids start with `colors_`, their
      // page is their face, and colours are not traced.
      final isColor = j['type'] == 'color';
      // Picture and word cards have no script; their id starts with the
      // category.
      final prefix = isShape
          ? 'shapes'
          : isColor
          ? 'colors'
          : isPicture
          ? j['category']
          : j['script'];
      if (isShape && j['script'] != null)
        err('${f.path}: a shape card has no "script"');
      if (isShape && j['coloringPageId'] == null)
        err('${f.path}: a shape card needs a coloring page (its face)');
      if (isColor && j['script'] != null)
        err('${f.path}: a colour card has no "script"');
      if (isColor && j['coloringPageId'] == null)
        err('${f.path}: a colour card needs a coloring page (its face)');
      if (isColor && (j['strokeSetId'] != null || j['letters'] != null))
        err('${f.path}: a colour card is not traced (no strokes or letters)');
      if (prefix is! String) {
        err(
          '${f.path}: ${isPicture ? 'picture card needs a "category"' : 'card needs a "script"'}',
        );
      } else if (!id.startsWith('${prefix}_')) {
        err('${f.path}: card id must start with "${prefix}_"');
      }
      if (isPicture && !knownCategories.contains(j['category']))
        err('${f.path}: unknown category ${j['category']}');
      if (isPicture && j['coloringPageId'] == null)
        err('${f.path}: a picture card needs a coloring page (its picture)');
      if (sid0(j) case final s?) tracedCards.add(s);
      if (j['type'] == 'word' || j['letters'] != null) {
        final letters = (j['letters'] as List?)?.cast<String>() ?? [];
        if (letters.isEmpty) err('${f.path}: a word card needs "letters"');
        for (final l in letters) {
          wordLetters.add((f.path, l));
        }
      }
      final sid = j['strokeSetId'];
      if (sid != null && !strokeIds.contains(sid))
        err('${f.path}: missing stroke set $sid');
      final pid = j['coloringPageId'];
      if (pid != null && !pageIds.contains(pid))
        err('${f.path}: missing coloring page $pid');
      // Games listed on a card may be added later; only warn.
      for (final g in ((j['gameIds'] as List?) ?? const <dynamic>[])) {
        if (!gameIds.contains(g) && missingGames.add('${pack.path}:$g'))
          warn('${pack.path}: game $g has no data file (listed on cards)');
      }
      if ((j['names'] as Map?)?['en'] == null)
        err('${f.path}: missing "en" name clip');
      // Voice is on-device TTS at v1, so absent audio files are warnings only.
      for (final p in ((j['names'] as Map?)?.values ?? const <dynamic>[])) {
        if (!File('${pack.path}/$p').existsSync()) {
          warn('${f.path}: audio $p not found (TTS fallback)');
        } else {
          checkClipDeclared(f, pack, p);
        }
      }
      // `sounds` (ADR-059, ADR-063): letters list placeholder phonics, so a
      // missing one is a warning. A picture card lists its call (moo) only
      // when the recording is added, so a listed file must exist.
      final sounds = j['sounds'];
      if (sounds != null && sounds is! Map)
        err('${f.path}: "sounds" must map a locale to a clip path');
      for (final p in ((sounds as Map?)?.values ?? const <dynamic>[])) {
        if (p is! String || !p.startsWith('audio/')) {
          err('${f.path}: sound clip $p must be a path under audio/');
        } else if (File('${pack.path}/$p').existsSync()) {
          checkClipDeclared(f, pack, p);
        } else if (j['type'] == 'picture') {
          err('${f.path}: sound clip $p not found');
        } else {
          warn('${f.path}: sound clip $p not found (TTS fallback)');
        }
      }
      final words = ((j['pictureWordsByLocale'] as Map?)?['en'] as List?) ?? [];
      if (words.isEmpty &&
          !isPicture &&
          !isShape &&
          !isColor &&
          j['type'] != 'number')
        err('${f.path}: needs at least one English picture word');
      final byLocale = (j['pictureWordsByLocale'] as Map?) ?? const {};
      for (final list in byLocale.values) {
        for (final w in (list as List).cast<Map<String, dynamic>>()) {
          if (w['audio'] case final String a
              when File('${pack.path}/$a').existsSync()) {
            checkClipDeclared(f, pack, a);
          }
          final picture = w['picture'];
          if (picture != null && picture is! String)
            err(
              '${f.path}: picture word "${w['word']}" picture must be a page id',
            );
          wordPictures.add((
            f.path,
            w['word'] as String,
            picture is String ? picture : null,
          ));
        }
      }
    }
  }
  if (!voiceLocales.contains('en')) err('${root.path}: no "en" voice pack');
  for (final (path, locale) in stringLocales) {
    if (!voiceLocales.contains(locale))
      err('$path: no voice pack for locale $locale');
  }
  for (final (path, letter) in wordLetters) {
    if (!tracedCards.contains(letter))
      err('$path: letter "$letter" is not a card with strokes');
  }
  // A picture word without a picture shows a quiet speaker in Meet, so it
  // is only a warning; one naming a page that does not exist is an error.
  for (final (path, word, picture) in wordPictures) {
    if (picture == null) {
      warn('$path: picture word "$word" has no picture (Meet shows a speaker)');
    } else if (!allPageIds.contains(picture)) {
      err('$path: picture word "$word" names missing page $picture');
    }
  }
  for (final (path, face) in cardFaces) {
    if (!cardIds.contains(face)) err('$path: face "$face" is not a card id');
  }
  // The wardrobe sits beside the packs (assets/wardrobe/).
  final wardrobe = validateWardrobe(
    File('${root.parent.path}/wardrobe/wardrobe.json'),
  );
  if (warnings.isNotEmpty)
    stdout.writeln('${warnings.length} warnings (e.g. ${warnings.first})');
  if (errors.isNotEmpty) {
    for (final e in errors) {
      stderr.writeln('ERROR $e');
    }
    exit(1);
  }
  stdout.writeln(
    'Content OK: ${cardIds.length} cards, $wardrobe wardrobe items',
  );
}

/// Wardrobe styles and slots the app can draw; keep in step with
/// `WardrobeStyle` and `WardrobeSlot` (lib/core/wardrobe/wardrobe_item.dart).
const wardrobeStyles = {
  'partyHat': 'head',
  'flower': 'head',
  'cap': 'head',
  'crown': 'head',
  'roundGlasses': 'eyes',
  'sunglasses': 'eyes',
  'bowTie': 'neck',
  'scarf': 'neck',
};

/// Checks the buddy wardrobe (FR-RWD-03, CONTENT_SPEC → Wardrobe). Returns
/// the number of items.
int validateWardrobe(File f) {
  if (!f.existsSync()) {
    err('${f.path}: missing wardrobe file');
    return 0;
  }
  final j = readJson(f);
  final items = j?['items'];
  if (items is! List || items.isEmpty) {
    err('${f.path}: needs a non-empty "items" list');
    return 0;
  }
  final ids = <String>{};
  for (final i in items) {
    if (i is! Map<String, dynamic>) {
      err('${f.path}: every item must be an object');
      continue;
    }
    final id = i['id'];
    final where = '${f.path}: item $id';
    if (id is! String || !id.startsWith('wardrobe_')) {
      err('$where: id must start with "wardrobe_"');
    } else if (!ids.add(id)) {
      err('$where: duplicate id');
    }
    final style = i['style'];
    if (!wardrobeStyles.containsKey(style)) {
      err('$where: unknown style $style');
    } else if (i['slot'] != wardrobeStyles[style]) {
      err('$where: a $style is worn on "${wardrobeStyles[style]}"');
    }
    final rgb = i['rgb'];
    if (rgb is! String || !RegExp(r'^#[0-9A-Fa-f]{6}$').hasMatch(rgb)) {
      err('$where: rgb must be #RRGGBB');
    }
    // Prices are shown as star pips, so keep them few enough to count.
    final price = i['price'];
    if (price is! int || price < 1 || price > 6) {
      err('$where: price must be a whole number 1-6');
    }
    final name = i['name'];
    if (name is! String || name.trim().isEmpty) {
      err('$where: needs a spoken "name"');
    }
  }
  return ids.length;
}
