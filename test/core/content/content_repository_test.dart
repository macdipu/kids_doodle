import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_kids_doodle/core/content/content_repository.dart';
import 'package:smart_kids_doodle/core/content/pack_assets.dart';
import 'package:smart_kids_doodle/core/content/pack_manager.dart';
import 'package:smart_kids_doodle/core/db/app_database.dart';
import 'package:smart_kids_doodle/core/domain/content_models.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/games/game_registry.dart';

/// Reads the real pack files from the repo so tests cover shipped content.
class DiskPackAssets implements PackAssets {
  @override
  Future<List<String>> list(String prefix) async =>
      Directory(prefix)
          .listSync(recursive: true)
          .whereType<File>()
          // Asset paths always use '/', also on Windows.
          .map((f) => f.path.replaceAll(r'\', '/'))
          .where((p) => p.startsWith(prefix))
          .toList()
        ..sort();

  @override
  Future<String> loadString(String path) => File(path).readAsString();
}

class MapPackAssets implements PackAssets {
  MapPackAssets(this.files);
  final Map<String, String> files;

  @override
  Future<List<String>> list(String prefix) async =>
      files.keys.where((k) => k.startsWith(prefix)).toList();

  @override
  Future<String> loadString(String path) async => files[path]!;
}

void main() {
  late ContentRepository repo;

  setUpAll(() async {
    repo = await ContentRepository.load(DiskPackAssets());
  });

  test('loads numbers 0–20 on the beach in order; 10–20 trace their '
      'digits', () {
    final cards = repo.cardsFor(WorldId.beach123);
    expect(cards.map((c) => c.id), [for (var n = 0; n <= 20; n++) 'latin_$n']);
    for (final (n, c) in cards.indexed) {
      expect(c.type, CardType.number);
      expect(c.numericValue, n);
      expect(c.group, 'numbers');
      final digits = repo.traceSets(c.id).map((s) => s.id).toList();
      expect(digits, [for (final d in '$n'.split('')) 'latin_$d']);
    }
  });

  test('loads the 12 shapes on the mountain in order, each with strokes '
      'and its page as its face', () {
    final cards = repo.cardsFor(WorldId.shapeMountain);
    expect(cards.map((c) => c.id), [
      for (final s in [
        'circle',
        'square',
        'triangle',
        'star',
        'heart',
        'diamond',
        'oval',
        'rectangle',
        'pentagon',
        'hexagon',
        'crescent',
        'cross',
      ])
        'shapes_$s',
    ]);
    for (final (i, c) in cards.indexed) {
      expect(c.type, CardType.shape);
      expect(c.order, i + 1);
      expect(c.group, 'shapes');
      expect(c.script, isNull);
      expect(c.showsPicture, isTrue, reason: 'a shape face is never text');
      expect(repo.strokes(c.id)?.id, c.id);
      expect(repo.page(c.coloringPageId!), isNotNull);
      expect(c.gameIds, isNotEmpty);
    }
    // Neighbours start on different games (ADR-032).
    for (var i = 1; i < cards.length; i++) {
      expect(cards[i].gameIds.first, isNot(cards[i - 1].gameIds.first));
    }
  });

  test('loads the 10 colours on the lake in order, none traced, each with '
      'its page as its face', () {
    final cards = repo.cardsFor(WorldId.colorLake);
    expect(cards.map((c) => c.id), [
      for (final s in [
        'red',
        'blue',
        'yellow',
        'green',
        'orange',
        'purple',
        'pink',
        'brown',
        'black',
        'white',
      ])
        'colors_$s',
    ]);
    for (final (i, c) in cards.indexed) {
      expect(c.type, CardType.color);
      expect(c.order, i + 1);
      expect(c.group, 'colors');
      expect(c.script, isNull);
      expect(c.isColor, isTrue);
      expect(c.showsPicture, isTrue, reason: 'a colour face is never text');
      expect(c.strokeSetId, isNull, reason: 'colours are not traced');
      expect(c.canTrace, isFalse);
      expect(repo.strokes(c.id), isNull);
      final page = repo.page(c.coloringPageId!)!;
      // The picture's main colour is the card's colour.
      expect(page.palette.first, isNotEmpty);
      expect(
        page.regions.where((r) => r.targetColor == 0),
        isNotEmpty,
        reason: c.id,
      );
      expect(c.gameIds, isNotEmpty);
    }
    expect(
      [for (final c in cards) repo.page(c.coloringPageId!)!.palette.first],
      [
        '#E53935',
        '#1E88E5',
        '#FDD835',
        '#43A047',
        '#FB8C00',
        '#8E24AA',
        '#F48FB1',
        '#795548',
        '#212121',
        '#FFFFFF',
      ],
    );
    for (var i = 1; i < cards.length; i++) {
      expect(cards[i].gameIds.first, isNot(cards[i - 1].gameIds.first));
    }
  });

  test('loads all 26 shipped uppercase letters in order, nothing skipped', () {
    expect(repo.skipped, isEmpty);
    final cards = repo.cardsFor(WorldId.abcForest, type: CardType.letterUpper);
    expect(cards, hasLength(26));
    expect(cards.first.id, 'latin_A');
    expect(cards.last.id, 'latin_Z');
    expect(
      cards.map((c) => c.order),
      orderedEquals(List.generate(26, (i) => i + 1)),
    );
  });

  test('loads lowercase a–z after the uppercase, each paired with its '
      'uppercase card', () {
    final cards = repo.cardsFor(WorldId.abcForest, type: CardType.letterLower);
    expect(cards.map((c) => c.id), [
      for (var i = 0; i < 26; i++) 'latin_lower_${String.fromCharCode(97 + i)}',
    ]);
    for (final (i, c) in cards.indexed) {
      final upper = repo.card('latin_${String.fromCharCode(65 + i)}')!;
      expect(c.order, 27 + i);
      expect(c.display, String.fromCharCode(97 + i));
      expect(c.group, 'letters');
      expect(c.gameIds, upper.gameIds, reason: c.id);
      expect(repo.pictureWords(c.id), repo.pictureWords(upper.id));
      expect(repo.traceSets(c.id).single.id, c.id);
    }
    // i and j end with their dot.
    for (final id in ['latin_lower_i', 'latin_lower_j']) {
      expect(repo.strokes(id)!.strokes.last.isDot, isTrue, reason: id);
    }
    // The ABC world lists A–Z, then a–z, then the words.
    final all = repo.cardsFor(WorldId.abcForest).map((c) => c.id).toList();
    expect(all.indexOf('latin_lower_a'), all.indexOf('latin_Z') + 1);
    expect(all.indexOf('words_cat'), greaterThan(all.indexOf('latin_lower_z')));
  });

  test('every game is played from some card; letters keep 2+ letter games', () {
    final cards = [for (final w in WorldId.values) ...repo.cardsFor(w)];
    final listed = {for (final c in cards) ...c.gameIds};
    expect(GameRegistry.games.keys.toSet().difference(listed), isEmpty);
    // The drag games moved to shape, colour and number cards (ADR-062).
    const drag = {
      'shape_sorter', 'shadow_match', 'color_sort', 'size_order', //
      'number_train', 'count_drop', 'build_picture',
    };
    final letters = cards.where(
      (c) => c.type == CardType.letterUpper || c.type == CardType.letterLower,
    );
    expect(letters, hasLength(52));
    for (final c in letters) {
      final games = [
        for (final g in c.gameIds)
          if (GameRegistry.of(g) != null && repo.game(g) != null) g,
      ];
      expect(games.length, greaterThanOrEqualTo(2), reason: c.id);
      expect(games.toSet().intersection(drag), isEmpty, reason: c.id);
    }
  });

  test('every card resolves its stroke set and coloring page', () {
    for (final c in repo.cardsFor(WorldId.abcForest)) {
      // A word has no stroke set of its own: one per letter.
      final sets = repo.traceSets(c.id);
      expect(sets, hasLength(c.isWord ? c.letters.length : 1), reason: c.id);
      for (final s in sets) {
        expect(s.strokes.first.points.length, greaterThan(1), reason: c.id);
      }
      expect(repo.page(c.coloringPageId!), isNotNull, reason: c.id);
    }
    expect(
      [for (final s in repo.traceSets('words_cat')) s.id],
      ['latin_C', 'latin_A', 'latin_T'],
    );
  });

  test('stroke points are parsed as normalised offsets', () {
    final a = repo.strokes('latin_A')!;
    expect(a.strokes, hasLength(3));
    expect(a.strokes.first.points.first.dx, closeTo(0.5, 1e-9));
  });

  test('name audio and picture words fall back to English', () async {
    final fr = await ContentRepository.load(DiskPackAssets(), locale: 'fr');
    expect(fr.nameAudio('latin_A'), 'audio/letters/a_name.m4a');
    expect(fr.pictureWords('latin_A').map((w) => w.word), contains('Apple'));
    expect(repo.card('nope'), isNull);
    expect(repo.strokes('nope'), isNull);
  });

  test('a corrupt file is skipped, not fatal', () async {
    final r = await ContentRepository.load(
      MapPackAssets({
        'assets/packs/p/pack.json': '{"id":"p","type":"script","version":1}',
        'assets/packs/p/cards/bad.json': '{not json',
      }),
    );
    expect(r.skipped, ['assets/packs/p/cards/bad.json']);
    expect(r.packs.single.id, 'p');
  });

  test('PackManager records bundled packs and is idempotent', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final pm = PackManager(db, repo.packs);
    await pm.ensureBundledInstalled();
    await pm.ensureBundledInstalled();
    final installed = await pm.installed();
    expect(installed.map((p) => p.packId), [
      'nature',
      'script_latin',
      'voice_en',
    ]);
    expect(pm.available(), hasLength(3));
  });
}
