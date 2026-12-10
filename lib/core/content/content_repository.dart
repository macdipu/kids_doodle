import 'dart:convert';

import 'package:smart_kids_doodle/core/content/pack_assets.dart';
import 'package:smart_kids_doodle/core/content/pack_info.dart';
import 'package:smart_kids_doodle/core/domain/content_models.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';

const packsRoot = 'assets/packs/';

/// Loads every bundled pack once and serves cards, strokes and pages by id.
///
/// Bad files are skipped (the validator should prevent them): a child never
/// sees an error, so a corrupt card is simply hidden (docs/TESTING.md).
class ContentRepository {
  ContentRepository._(
    this.locale,
    this.packs,
    this._cards,
    this._strokes,
    this._pages,
    this.skipped,
  );

  final String locale;
  final List<PackInfo> packs;
  final Map<String, ContentCard> _cards;
  final Map<String, StrokeSet> _strokes;
  final Map<String, ColoringPage> _pages;

  /// Paths that failed to parse; logged locally by the caller.
  final List<String> skipped;

  static Future<ContentRepository> load(
    PackAssets assets, {
    String locale = 'en',
  }) async {
    final paths = await assets.list(packsRoot);
    final packs = <PackInfo>[];
    final cards = <String, ContentCard>{};
    final strokes = <String, StrokeSet>{};
    final pages = <String, ColoringPage>{};
    final skipped = <String>[];

    Future<T?> parse<T>(
      String path,
      T Function(Map<String, dynamic>) from,
    ) async {
      try {
        final json = jsonDecode(await assets.loadString(path));
        return from(json as Map<String, dynamic>);
      } on Object {
        skipped.add(path);
        return null;
      }
    }

    for (final path in paths.where((p) => p.endsWith('.json'))) {
      final rel = path.substring(packsRoot.length);
      final parts = rel.split('/');
      if (parts.length == 2 && parts[1] == 'pack.json') {
        final p = await parse(path, PackInfo.fromJson);
        if (p != null) packs.add(p);
      } else if (parts.length == 3) {
        switch (parts[1]) {
          case 'cards':
            final c = await parse(path, ContentCard.fromJson);
            if (c != null) cards[c.id] = c;
          case 'strokes':
            final s = await parse(path, StrokeSet.fromJson);
            if (s != null) strokes[s.id] = s;
          case 'pages':
            final p = await parse(path, ColoringPage.fromJson);
            if (p != null) pages[p.id] = p;
        }
      }
    }
    return ContentRepository._(locale, packs, cards, strokes, pages, skipped);
  }

  ContentCard? card(String id) => _cards[id];

  /// Cards for a world in teaching order, optionally filtered by type.
  List<ContentCard> cardsFor(WorldId world, {CardType? type}) {
    final list =
        _cards.values
            .where((c) => c.world == world && (type == null || c.type == type))
            .toList()
          ..sort((a, b) => a.order.compareTo(b.order));
    return list;
  }

  /// Stroke set for a card, or null if the card or its strokes are missing.
  StrokeSet? strokes(String cardId) {
    final id = _cards[cardId]?.strokeSetId;
    return id == null ? null : _strokes[id];
  }

  ColoringPage? page(String id) => _pages[id];

  /// Audio path for a card name in the active locale, falling back to English.
  String? nameAudio(String cardId) {
    final names = _cards[cardId]?.names;
    return names?[locale] ?? names?['en'];
  }

  List<PictureWord> pictureWords(String cardId) {
    final words = _cards[cardId]?.pictureWordsByLocale;
    return words?[locale] ?? words?['en'] ?? const [];
  }
}
