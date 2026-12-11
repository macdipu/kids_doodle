import 'dart:convert';

import 'package:smart_kids_doodle/core/content/pack_assets.dart';
import 'package:smart_kids_doodle/core/content/pack_info.dart';
import 'package:smart_kids_doodle/core/domain/content_models.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/games/game_data.dart';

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
    this._games,
    this._strings,
    this.skipped,
  );

  final String locale;
  final List<PackInfo> packs;
  final Map<String, ContentCard> _cards;
  final Map<String, StrokeSet> _strokes;
  final Map<String, ColoringPage> _pages;
  final Map<String, GameData> _games;

  /// Spoken strings by locale, merged from every pack's `strings/*.json`.
  final Map<String, Map<String, String>> _strings;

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
    final games = <String, GameData>{};
    final strings = <String, Map<String, String>>{};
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
          case 'games':
            final g = await parse(path, GameData.fromJson);
            if (g != null) games[g.id] = g;
          case 'strings':
            final s = await parse(path, _LocaleStrings.fromJson);
            if (s != null) (strings[s.locale] ??= {}).addAll(s.strings);
        }
      }
    }
    return ContentRepository._(
      locale,
      packs,
      cards,
      strokes,
      pages,
      games,
      strings,
      skipped,
    );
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

  /// The stroke sets to trace for a card, in order: a word's letters, or
  /// the card's own set. Empty if any is missing (the card is then hidden).
  List<StrokeSet> traceSets(String cardId) {
    final card = _cards[cardId];
    if (card == null) return const [];
    final ids = card.letters.isEmpty ? [cardId] : card.letters;
    final sets = [for (final id in ids) strokes(id)];
    return sets.contains(null) ? const [] : sets.cast<StrokeSet>();
  }

  ColoringPage? page(String id) => _pages[id];

  /// Round data for a game, or null if its file is missing or invalid.
  GameData? game(String id) => _games[id];

  /// The card whose coloring page is [pageId] (to resume from the gallery).
  ContentCard? cardForPage(String pageId) {
    for (final c in _cards.values) {
      if (c.coloringPageId == pageId) return c;
    }
    return null;
  }

  /// Audio path for a card name in [locale] (default: the load locale),
  /// falling back to English.
  String? nameAudio(String cardId, {String? locale}) {
    final names = _cards[cardId]?.names;
    return names?[locale ?? this.locale] ?? names?['en'];
  }

  /// Picture words in [locale] (default: the load locale), falling back to
  /// English.
  List<PictureWord> pictureWords(String cardId, {String? locale}) {
    final words = _cards[cardId]?.pictureWordsByLocale;
    return words?[locale ?? this.locale] ?? words?['en'] ?? const [];
  }

  /// The spoken strings of [locale] (key to text); empty if none ship.
  Map<String, String> strings(String locale) => _strings[locale] ?? const {};

  /// Installed spoken languages, one per locale (FR-LOC-01, FR-AUD-03).
  List<PackInfo> get voicePacks {
    final seen = <String>{};
    return [
      for (final p in packs)
        if (p.isVoice && seen.add(p.locale!)) p,
    ];
  }

  /// The voice pack of [locale], or null if it is not installed.
  PackInfo? voicePack(String locale) =>
      voicePacks.where((p) => p.locale == locale).firstOrNull;

  /// Installed alphabets, one per script (FR-LOC-01).
  List<PackInfo> get scriptPacks {
    final seen = <ScriptId>{};
    return [
      for (final p in packs)
        if (p.isScript && seen.add(p.script!)) p,
    ];
  }
}

/// One `strings/*.json` file: `{"locale": "en", "strings": {key: text}}`.
class _LocaleStrings {
  _LocaleStrings(this.locale, this.strings);

  factory _LocaleStrings.fromJson(Map<String, dynamic> json) => _LocaleStrings(
    json['locale'] as String,
    (json['strings'] as Map<String, dynamic>).map(
      (k, v) => MapEntry(k, v as String),
    ),
  );

  final String locale;
  final Map<String, String> strings;
}
