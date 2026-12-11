import 'package:flutter/foundation.dart';
import 'package:smart_kids_doodle/core/audio/audio_service.dart';
import 'package:smart_kids_doodle/core/audio/clip_player.dart';
import 'package:smart_kids_doodle/core/content/phrasebook.dart';

/// Says things in the active child's voice language (FR-LOC-01). Screens
/// and controllers speak through this, never with literal text: the words
/// come from the [Phrasebook] (see there for the fallback chain).
///
/// Card audio is clip first (ADR-063): a card's recorded name or sound is
/// played when its pack ships the file, else the text is spoken, so a
/// recording dropped into a pack needs no code change.
///
/// The phrasebook is read at each call, so a parent's change of language
/// applies at once, without a restart.
class Voice {
  Voice(this._audio, this._book, {this.clips = const NoClipPlayer()});

  final AudioService _audio;
  final Phrasebook Function() _book;

  /// Recorded clips, tried before speech for card names and sounds.
  final ClipPlayer clips;

  /// The phrasebook for the active child right now.
  Phrasebook get book => _book();

  /// A fixed prompt or praise by key; silence if no locale has it.
  Future<void> line(String key, {Map<String, Object> args = const {}}) =>
      say(book.line(key, args: args));

  /// A card's name: its recorded `names` clip when one ships, else spoken.
  /// An unknown card is silent.
  Future<void> card(String cardId) {
    final b = book;
    return clipOr(b.nameClip(cardId), b.card(cardId));
  }

  /// A card's recorded sound (a letter's phonic, an animal's call: its
  /// `sounds` clip) when one ships, else [fallback] spoken (ADR-059).
  /// Never throws.
  Future<void> cardSound(String cardId, {Phrase? fallback}) =>
      clipOr(book.soundClip(cardId), fallback);

  /// The clip at [path] when it ships, else [fallback] spoken (ADR-063).
  /// A missing clip is not an error: the child hears the speech. Never
  /// throws.
  Future<void> clipOr(String? path, Phrase? fallback) async {
    // No await when there is surely no clip, so speech keeps its order.
    if (mayPlay(path) && await clip(path)) return;
    await say(fallback);
  }

  /// Whether a clip at [path] might play: false, decided without waiting,
  /// when [path] is null or surely does not ship (or the voice is off).
  /// Callers test this before awaiting [clip], so that fallback speech
  /// starts at once and keeps its place before later lines.
  bool mayPlay(String? path) => path != null && clips.has(path) != false;

  /// Plays the clip at [path] (pack-relative) as the voice, cutting any
  /// speech still going. False when there is no such clip. Never throws.
  Future<bool> clip(String? path) async {
    if (path == null || !mayPlay(path)) return false;
    if (!await clips.play(path)) return false;
    // The clip is the voice now: cut any speech still going.
    try {
      await _audio.stop();
    } on Object catch (e) {
      debugPrint('Stopping speech failed (ignored): $e');
    }
    return true;
  }

  /// A name that reaches the code as English text (a colour, a shape).
  Future<void> word(String text) => say(book.word(text));

  /// Text as it is (a nickname, or a phrase already built from names).
  Future<void> text(String raw) => say(book.text(raw));

  /// Speaks [phrase]; nothing for null or blank. Never throws.
  Future<void> say(Phrase? phrase) async {
    if (phrase == null || phrase.text.trim().isEmpty) return;
    try {
      await _audio.speak(phrase.text, language: phrase.language);
    } on Object catch (e) {
      debugPrint('Speaking failed (ignored): $e');
    }
  }
}
