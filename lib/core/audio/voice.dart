import 'package:flutter/foundation.dart';
import 'package:smart_kids_doodle/core/audio/audio_service.dart';
import 'package:smart_kids_doodle/core/content/phrasebook.dart';

/// Says things in the active child's voice language (FR-LOC-01). Screens
/// and controllers speak through this, never with literal text: the words
/// come from the [Phrasebook] (see there for the fallback chain).
///
/// The phrasebook is read at each call, so a parent's change of language
/// applies at once, without a restart.
class Voice {
  Voice(this._audio, this._book);

  final AudioService _audio;
  final Phrasebook Function() _book;

  /// The phrasebook for the active child right now.
  Phrasebook get book => _book();

  /// A fixed prompt or praise by key; silence if no locale has it.
  Future<void> line(String key, {Map<String, Object> args = const {}}) =>
      say(book.line(key, args: args));

  /// A card's name.
  Future<void> card(String cardId) => say(book.card(cardId));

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
