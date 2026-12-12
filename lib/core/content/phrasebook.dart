import 'package:smart_kids_doodle/core/content/content_repository.dart';
import 'package:smart_kids_doodle/core/domain/content_models.dart';

/// Something to say aloud and the TTS language to say it in (null keeps
/// the engine's current language).
class Phrase {
  const Phrase(this.text, this.language);

  final String text;
  final String? language;

  @override
  String toString() => '$text ($language)';
}

/// What the app says, in a child's voice language (FR-LOC-01, FR-AUD-03).
///
/// Every spoken string comes from the `strings/*.json` files of the bundled
/// packs, keyed by locale, so a new language is assets only (ADR-057):
///
/// - `line(key)`: fixed prompts and praise (`prompt.hello`,
///   `praise.great_job`). The child's locale, then `en`, then silence.
/// - `card(id)`: a card's name (`card.latin_A`). The child's locale, then
///   `en`, then the card's `display`, which is its English name.
/// - `word(text)`: a name that reaches the code as English text from data
///   or a palette (`red`, `light blue`, `Stripes`): `word.<text>` in the
///   child's locale, then `en`, then the text itself.
///
/// A string found in English is said with the English TTS voice; anything
/// else with the child's. Never throws: a child must not see an error.
class Phrasebook {
  Phrasebook(this._repo, this.locale);

  static const fallbackLocale = 'en';

  final ContentRepository? _repo;

  /// The child's voice language (`ProfileSettings.voiceLocale`).
  final String locale;

  /// The TTS language for the child's locale: its voice pack's
  /// `ttsLanguage`, else the locale code itself.
  String? get language => _languageOf(locale);

  String? _languageOf(String l) =>
      _repo == null ? null : _repo.voicePack(l)?.ttsLanguage ?? l;

  /// Looks [key] up in the child's locale, then English.
  Phrase? _lookup(String key) {
    final repo = _repo;
    if (repo == null) return null;
    final own = repo.strings(locale)[key];
    if (own != null) return Phrase(own, language);
    final en = repo.strings(fallbackLocale)[key];
    if (en != null) return Phrase(en, _languageOf(fallbackLocale));
    return null;
  }

  /// A fixed line; `{name}`-style placeholders are filled from [args].
  /// Null (silence) when neither the locale nor English has it.
  Phrase? line(String key, {Map<String, Object> args = const {}}) {
    final p = _lookup(key);
    if (p == null) return null;
    var text = p.text;
    for (final MapEntry(:key, :value) in args.entries) {
      text = text.replaceAll('{$key}', '$value');
    }
    return Phrase(text, p.language);
  }

  /// The keys starting with [prefix] (e.g. `praise.`), sorted: the child's
  /// locale's when it has any, else English's. Lets a voice pack add or
  /// drop variants of a line without a code change.
  List<String> keysWithPrefix(String prefix) {
    final repo = _repo;
    if (repo == null) return const [];
    List<String> of(String l) => [
      for (final k in repo.strings(l).keys)
        if (k.startsWith(prefix)) k,
    ]..sort();
    final own = of(locale);
    return own.isNotEmpty ? own : of(fallbackLocale);
  }

  /// The spoken name of card [cardId]; null for an unknown card.
  Phrase? card(String cardId) {
    final found = _lookup('card.$cardId');
    if (found != null) return found;
    final display = _repo?.card(cardId)?.display;
    return display == null ? null : Phrase(display, language);
  }

  /// The text of [card]'s name, for building a longer phrase.
  String cardName(String cardId) => card(cardId)?.text ?? cardId;

  /// The pack-relative path of [cardId]'s recorded name (`names`) in the
  /// child's locale; the English one only when the locale has no
  /// `card.<id>` string, so the name would be said in English anyway. Null
  /// if there is none. The file itself may not ship (ADR-063).
  String? nameClip(String cardId) {
    final repo = _repo;
    final names = repo?.card(cardId)?.names;
    if (repo == null || names == null) return null;
    if (names[locale] case final own?) return own;
    if (repo.strings(locale).containsKey('card.$cardId')) return null;
    return names[fallbackLocale];
  }

  /// The pack-relative path of [cardId]'s recorded sound (a letter's
  /// phonic, an animal's call: `sounds`) in the child's locale, then
  /// English; null if the card lists none. The file itself may not ship
  /// (ADR-059).
  String? soundClip(String cardId) {
    final sounds = _repo?.card(cardId)?.sounds;
    return sounds?[locale] ?? sounds?[fallbackLocale];
  }

  /// A name given as English text, translated when the locale has it.
  Phrase word(String text) => _lookup('word.$text') ?? Phrase(text, language);

  /// Text said as it is (a nickname, a number), in the child's language.
  Phrase text(String raw) => Phrase(raw, language);

  /// The picture words of [cardId] in the child's locale (or English), with
  /// the language to say them in.
  (List<PictureWord>, String?) pictureWords(String cardId) {
    final repo = _repo;
    if (repo == null) return (const [], null);
    final byLocale = repo.card(cardId)?.pictureWordsByLocale ?? const {};
    if (byLocale[locale] case final own?) return (own, language);
    return (byLocale[fallbackLocale] ?? const [], _languageOf(fallbackLocale));
  }
}
